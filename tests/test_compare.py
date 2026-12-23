# SPDX-License-Identifier: MIT
from pathlib import Path
import subprocess
import sys
import tempfile
from threading import Barrier, Event
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from compare import (RASTER_IDLE_SECONDS, RASTER_LIMIT_SECONDS, checked_side,
                     convert_pages, differences, rasterize_pair)
from PIL import Image


class PopplerProgress(unittest.TestCase):
    def setUp(self):
        folder = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.proof = folder / "comparison.pdf"
        self.stop = Event()
        self.launch = self.enterContext(patch("compare.subprocess.Popen"))
        self.process = self.launch.return_value.__enter__.return_value
        self.process.poll.return_value = None
        self.process.returncode = 0
        self.now = 0
        self.enterContext(patch("compare.monotonic", side_effect=lambda: self.now))

    def simulate(self, events):
        ticks = iter(events)

        def communicate(timeout=None):
            # No timeout is supplied when draining a killed process.
            tick = next(ticks, None) if timeout else None
            if tick is None:
                self.process.poll.return_value = self.process.returncode
                return None, b""
            self.now, page = tick
            if page:
                (self.proof.parent / f"page-{page}.png").write_bytes(b"progress")
            raise subprocess.TimeoutExpired("pdftoppm", timeout)

        self.process.communicate.side_effect = communicate
        convert_pages("pdftoppm", self.proof, self.stop)

    def test_progress_outlives_old_deadline_without_restarting(self):
        self.simulate([(60, 1), (119, 2), (150, 3)])
        self.launch.assert_called_once_with(
            ["pdftoppm", "-r", "120", "-png", str(self.proof), str(self.proof.parent / "page")],
            cwd=self.proof.parent, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
        self.process.kill.assert_not_called()

    def test_stall_and_writes_to_the_same_page_do_not_extend_deadline(self):
        with self.assertRaisesRegex(ValueError, "stalled"):
            self.simulate([(10, 1), (70, 1), (10 + RASTER_IDLE_SECONDS, 1)])
        self.process.kill.assert_called_once()
        self.process.communicate.assert_called_with()

    def test_hard_limit_even_with_new_pages(self):
        with self.assertRaisesRegex(ValueError, "exceeded"):
            self.simulate([(i, i) for i in range(60, RASTER_LIMIT_SECONDS, 60)] +
                          [(RASTER_LIMIT_SECONDS, 99)])
        self.process.kill.assert_called_once()
        self.process.communicate.assert_called_with()

    def test_cancellation_reaps_child(self):
        self.stop.set()
        with self.assertRaisesRegex(ValueError, "cancelled"):
            self.simulate([(5, None)])
        self.process.kill.assert_called_once()
        self.process.communicate.assert_called_with()

    def test_nonzero_exit_is_not_success_even_after_progress(self):
        self.process.returncode = 7
        with self.assertRaises(subprocess.CalledProcessError) as failed:
            self.simulate([(60, 1)])
        self.assertEqual(failed.exception.returncode, 7)
        self.process.kill.assert_not_called()


class Comparison(unittest.TestCase):
    def setUp(self):
        self.inspect = self.enterContext(patch("compare.inspect_pdf", side_effect=self.document))

    @staticmethod
    def document(path):
        return dict(title="Proof", pages=[{}, {}, {"links": [path.parent.name]}])

    def proof(self, folder, name):
        directory = folder / name
        directory.mkdir()
        return directory / "comparison.pdf", ["font"]

    def test_concurrent_converters_keep_separate_outputs_and_base_order(self):
        results = []
        with tempfile.TemporaryDirectory() as tmp:
            for jobs in (1, 2):
                folder = Path(tmp) / str(jobs)
                folder.mkdir()
                sides = [self.proof(folder, name) for name in ("base", "candidate")]
                # A parallel comparison must also inspect structure while both
                # converters are active. The serial path needs no rendezvous.
                both = Barrier(3 if jobs == 2 else 1, timeout=10)

                def inspect(path):
                    if path.parent.name == "base":
                        both.wait()
                    return self.document(path)

                def convert(raster, proof, stop):
                    cwd = proof.parent
                    both.wait()
                    image = Image.new("RGB", (32, 32), "white")
                    for n in (3, 1, 2):
                        if n == 2 and cwd.name == "candidate":
                            image.putpixel((4, 5), (254, 255, 255))
                        image.save(cwd / f"page-{n}.png")

                self.inspect.side_effect = inspect
                with patch("compare.convert_pages", side_effect=convert):
                    prior, current = rasterize_pair("pdftoppm", *sides, jobs)
                for side, name in ((prior, "base"), (current, "candidate")):
                    self.assertEqual(side[1], [folder / name / f"page-{i}.png" for i in (1, 2, 3)])
                results.append(differences(prior, current, folder))
        self.assertEqual(*results)
        self.assertEqual(results[0]["changed_pages"]["2"]["pixels"], [4, 5, 5, 6])
        self.assertTrue(results[0]["changed_pages"]["3"]["links"])

    def test_one_failed_or_incomplete_side_never_yields_a_comparison(self):
        for jobs in (1, 2):
            for bad in ("base", "candidate"):
                with self.subTest(jobs=jobs, bad=bad), tempfile.TemporaryDirectory() as tmp:
                    sides = [self.proof(Path(tmp), name) for name in ("base", "candidate")]

                    def convert(raster, proof, stop):
                        cwd = proof.parent
                        if cwd.name == bad:
                            raise subprocess.CalledProcessError(1, raster)
                        for n in range(1, 4):
                            (cwd / f"page-{n}.png").touch()

                    with patch("compare.convert_pages", side_effect=convert):
                        with self.assertRaises(subprocess.CalledProcessError):
                            rasterize_pair("pdftoppm", *sides, jobs)
                    with patch("compare.convert_pages"):
                        with self.assertRaisesRegex(ValueError, "counts disagree"):
                            rasterize_pair("pdftoppm", *sides, jobs)

    def test_wrong_page_numbers_cannot_pass_with_the_right_count(self):
        with tempfile.TemporaryDirectory() as tmp:
            side = self.proof(Path(tmp), "candidate")
            for n in (1, 3, 4):
                (side[0].parent / f"page-{n}.png").touch()
            with self.assertRaisesRegex(ValueError, "sequence"):
                checked_side(side, self.document(side[0]))

    def test_failed_worker_cancels_peer_and_preserves_original_error(self):
        with tempfile.TemporaryDirectory() as tmp:
            sides = [self.proof(Path(tmp), name) for name in ("base", "candidate")]
            started = Barrier(2, timeout=5)
            cancelled = Event()

            def convert(raster, proof, stop):
                started.wait()
                if proof.parent.name == "candidate":
                    raise subprocess.CalledProcessError(9, raster)
                if stop.wait(5):
                    cancelled.set()

            with patch("compare.convert_pages", side_effect=convert):
                with self.assertRaises(subprocess.CalledProcessError) as failed:
                    rasterize_pair("pdftoppm", *sides, 2)
            self.assertEqual(failed.exception.returncode, 9)
            self.assertTrue(cancelled.is_set())

    def test_one_pixel_even_spread_and_invisible_link_change(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            a, b = folder / "a.png", folder / "b.png"
            image = Image.new("RGB", (32, 32), "white")
            image.save(a)
            image.putpixel((4, 5), (254, 255, 255))
            image.save(b)
            def side(images, last):
                return (dict(title="Proof", pages=[{}, {}, {"links": [last]}]), images, ["font"])
            source = side([a, a, a], "safe")
            self.assertTrue(differences(source, source, folder)["equivalent"])
            result = differences(source, side([a, b, a], "changed"), folder)
            self.assertFalse(result["equivalent"])
            self.assertEqual(result["spreads"], ["02-03"])
            self.assertEqual(result["changed_pages"]["2"]["pixels"], [4, 5, 5, 6])
            self.assertTrue(result["changed_pages"]["3"]["links"])
            for stem in ("detail", "difference"):
                self.assertTrue((folder / f"{stem}-2.png").is_file())
