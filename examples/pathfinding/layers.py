# SPDX-License-Identifier: MIT
"""Compare via prices on a two-layer classroom grid."""
import argparse
import json
from heapq import heappop, heappush
from astar import GOAL, START, WALLS, distance, neighbors

PORTALS = {(2, 3), (8, 3)}


def route(price):
    if price < 1:
        raise ValueError("A via must have a positive integer cost")
    start = (*START, 0)
    goal = (*GOAL, 0)
    best, previous = {start: 0}, {}
    heap = [(distance(START), 0, start)]
    while heap:
        _, cost, p = heappop(heap)
        if best[p] != cost:
            continue
        if p == goal:
            path = [p]
            while path[-1] != start:
                path.append(previous[path[-1]])
            path.reverse()
            changes = [a[:2] for a, b in zip(path, path[1:]) if a[2] != b[2]]
            return dict(price=price, cost=cost, moves=len(path)-1-len(changes),
                        vias=changes, path=path)
        x, y, layer = p
        walls = WALLS if layer == 0 else set()
        choices = [((u, v, layer), 1) for u, v in neighbors((x, y), walls)]
        if (x, y) in PORTALS:
            choices.append(((x, y, 1-layer), price))
        for q, step in choices:
            candidate = cost + step
            if candidate < best.get(q, float("inf")):
                best[q] = candidate
                previous[q] = p
                heappush(heap, (candidate + distance(q[:2]), candidate, q))
    raise ValueError("No path")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--via", type=int)
    via = parser.parse_args().via
    print(json.dumps(dict(portals=sorted(PORTALS), runs=[
        route(v) for v in ((2, 5) if via is None else (via,))])))
