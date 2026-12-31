# SPDX-License-Identifier: MIT
"""Publication file identities shared by fetching, preparation and validation."""
import re
from datetime import date
from pathlib import Path
from urllib.parse import urlsplit

REPO = "retroSoC/blit-assets"
RELEASES = f"https://github.com/{REPO}/releases"
WEB_HOSTS = {"raw.githubusercontent.com", "upload.wikimedia.org"}
# Permission covers individual resources, not arbitrary objects on shared CDNs.
PROFILE_MEDIA = {
    "https://cdn-resource.spacemit.com/file/officialweb/assets/images/products/productsummary/K3.webp":
        ("k3-render", "spacemit/web/k3.webp"),
    "https://cdn-resource.spacemit.com/file/chip/K3/K3_brief_en.pdf":
        ("k3-architecture", "spacemit/web/k3-architecture.png"),
    "https://cdn-resource.spacemit.com/file/officialweb/assets/images/products/productsummary/V100.webp":
        ("v100-render", "spacemit/web/v100.webp"),
    "https://cdn-resource.spacemit.com/file/chip/V100/v100_brief_en.pdf":
        ("v100-architecture", "spacemit/web/v100-architecture.png"),
    "https://occ-oss-prod.oss-cn-hangzhou.aliyuncs.com/userFiles/1355904/1774166425438/cc5505abab8bebeb763f0f743a61367a.jpg":
        ("c950-render", "xuantie/web/c950.jpg"),
    "https://occ-oss-prod.oss-cn-hangzhou.aliyuncs.com/userFiles/1355904/1774166625408/38d8d896f52ba2e0cd445db14c677e5b.png":
        ("c950-architecture", "xuantie/web/c950-architecture.png"),
}
# World Tour media use exact source and filename pairs. Do not open up a whole host.
ISHI_SLIDES = "https://ishi-kai.org/assets/presentation/2026/ISHI-KAI_JP_2026.pdf"
ISHI_DIGEST = "797454f23dfc058542fcd166c368c2a89980b63be6a0a34d19304599753c039b"
ISHI_IMAGES = {16: {116}, 17: {120}, 35: {296, 297}, 38: {312, 314, 315}, 39: {319, 320}}
OPENHW_SLIDES = "https://open-src-soc.org/2021-03/media/slides/3rd-RISC-V-Meeting-2021-03-31-17h00-Rick-O%27Connor.pdf"
OPENHW_FIGURE = {"page": 12, "object": "/Im66", "pages": 22,
                  "pdf_sha256": "4a0c6120a87eb5cba44c9555a958e208d917a83ff59759dfff8de9738ecc3976"}
# Seven lowRISC JPEGs also have a losslessly optimised CDN encoding.
DUAL_JPEGS = frozenset(('lc-m2.jpg', 'lc-m3.jpg', 'ld-m2.jpg', 'ld-m3.jpg', 'lw-57.jpg', 'lw-84.jpg', 'lw-87.jpg'))
TOUR_FILES = {
    "skyline-pulp.jpg":
        "https://images.unsplash.com/photo-1617181131392-2a36034ca818",
    "skyline-ihp.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/3/3c/Frankfurt_Oder_from_Orderturm_007.JPG",
    "skyline-lowrisc.jpg":
        "https://images.unsplash.com/photo-1629038767056-cbd4df86332b",
    "skyline-tiny-tapeout.jpg":
        "https://images.unsplash.com/photo-1649718686833-d56300951034",
    "skyline-openhw.jpg":
        "https://images.unsplash.com/photo-1487697858741-facd93fffd8d",
    "skyline-chipyard.jpg":
        "https://images.unsplash.com/photo-1720557685843-ae2831114ec7",
    "skyline-openroad.jpg":
        "https://images.unsplash.com/photo-1706493381509-98defe90a8aa",
    "skyline-ac3e.jpg":
        "https://images.unsplash.com/photo-1716467147949-d7c3b6aee7a3",
    "skyline-fossi.jpg":
        "https://images.unsplash.com/photo-1590716209211-ea74d5f63573",
    "skyline-ishi-kai.jpg":
        "https://images.unsplash.com/photo-1584660470766-20ac1a28c7fe",
    "skyline-xiangshan.jpg":
        "https://images.unsplash.com/photo-1701668910380-b44dcc028525",
    "skyline-wafer-space.jpg":
        "https://images.unsplash.com/photo-1628221680019-f28a2716e727",
    "skyline-shakti.jpg":
        "https://images.unsplash.com/photo-1724992609113-bb30249a2573",
    "skyline-auc.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/6/64/%D8%A7%D9%84%D9%82%D8%A7%D9%87%D8%B1%D9%87_%D8%A7%D9%84%D9%83%D8%A8%D8%B1%D9%8A.jpg",
    # The four-stop edition remains reproducible in historical comparisons.
    "asiasg-00.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/d/da/Aerial_view_of_the_Civic_District%2C_Singapore_River_and_Central_Business_District%2C_Singapore_-_20080518.jpg",
    "es-04.webp":
        "https://openecos.com/en/res/img/web/news/20261208/02.webp",
    "ez-19.webp":
        "https://openecos.com/en/res/img/web/news/20260227/16.webp",
    "gf1-i.jpg":
        "https://www.goodfreephotos.com/albums/switzerland/zurich/skyline-over-zurich-switzerland.jpg",
    "gf17-i.jpg":
        "https://www.goodfreephotos.com/albums/japan/tokyo/cityscape-view-of-tokyo-with-all-the-buildings-japan.jpg",
    "i24-03.png":
        "https://raw.githubusercontent.com/ishi-kai/ISHI-KAI_Multiple_Projects_OpenMPW_PTC06-1/0c9eec2799fbf4f19529e0bb261a8041a536de12/Submitted/all_members_layout_using.png",
    "idie-01.jpg":
        "https://raw.githubusercontent.com/ishi-kai/ISHI-KAI_Multiple_Projects_WaferSapce-GF180-1/ae2164f4467793373d5fd351330a96c95ceb744c/chip_photo/sample_die_01.jpg",
    "idie-03.jpg":
        "https://raw.githubusercontent.com/ishi-kai/ISHI-KAI_Multiple_Projects_WaferSapce-GF180-1/ae2164f4467793373d5fd351330a96c95ceb744c/chip_photo/File_158.JPG",
    "ifaire-02.jpg":
        "https://ishi-kai.org/assets/images/MFT2023/InverterPuzzle.jpg",
    "ifaire-03.jpg":
        "https://ishi-kai.org/assets/images/MFT2023/InverterPuzzle3D.jpg",
    "itbig-02.jpg":
        "https://www.ospn.jp/press/wp-content/uploads/2024/10/20241026_104239.jpeg",
    "p13-01.jpg":
        "https://asic.ethz.ch/2013/pulp_v1.jpg",
    "p13-06.jpg":
        "https://asic.ethz.ch/2013/pulp_die1.jpg",
    "pg-124.jpg":
        "https://pulp-platform.org/img/gallery/orconf/orconf_gapuino.jpg",
    "pg-14.jpg":
        "https://pulp-platform.org/img/gallery/efclsummer2024/luca.jpg",
    "pg-158.jpg":
        "https://pulp-platform.org/img/gallery/nips/gapuino.jpg",
    "pg-72.jpg":
        "https://pulp-platform.org/img/gallery/bologna/bolognaN1.jpg",
    "pg-84.jpg":
        "https://pulp-platform.org/img/gallery/hackathon/gal1.jpg",
    "pg-92.jpg":
        "https://pulp-platform.org/img/gallery/hackathon/gal5.jpg",
    "pimp-01.png":
        "https://pulp-platform.org/img/impl/IoTProc.png",
    "pimp-02.png":
        "https://pulp-platform.org/img/impl/cluster.png",
    "t1-01.png":
        "https://tinytapeout.com/images/whole_die.png",
    "t1-02.png":
        "https://tinytapeout.com/images/render.png",
    "t8-02.jpg":
        "https://tinytapeout.com/news/tt08-arrives/images/tt08.jpg",
    "t8-03.png":
        "https://tinytapeout.com/news/tt08-arrives/images/figure%20884.1.png",
    "tkit-02.jpg":
        "https://tinytapeout.com/news/tt-lending-library/images/fpga-kit.jpg",
    "tstart-01.jpg":
        "https://tinytapeout.com/news/tt02-silicon-bringup/images/Live.jpg",
    "tv-04.jpg":
        "https://fossi-foundation.org/blog/2025-09-21-orconf-2025-review/orconf-2025-groupphoto.jpg",
    "tw-01.jpg":
        "https://tinytapeout.com/news/bsc-workshop/images/matt.jpg",
    "tw-03.jpg":
        "https://tinytapeout.com/news/bsc-workshop/images/workshop.jpg",
    "tw-04.jpg":
        "https://tinytapeout.com/news/bsc-workshop/images/bcs.jpg",
    "va-09.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/1/1e/Ciutat_vella_vista.jpg",
    "w1-04.jpg":
        "https://wafer.space/assets/images/news/run1-wafers-arrived/tim-wafer-box.jpg",
    "w1-05.jpg":
        "https://wafer.space/assets/images/news/run1-wafers-arrived/wafer-first-look.jpg",
    "w1-07.jpg":
        "https://wafer.space/assets/images/news/run1-wafers-arrived/wafer-closeup.jpg",
    "wc-08.jpg":
        "https://wafer.space/assets/images/news/chip-on-board-progress/cob-on-vacuum-chuck.jpg",
    "wc-12.jpg":
        "https://wafer.space/assets/images/news/chip-on-board-progress/wirebonder-operator.jpg",
    "wc-14.jpg":
        "https://wafer.space/assets/images/news/chip-on-board-progress/cob-bonded-side-view.jpg",
    "wcoll-07.jpg":
        "https://wafer.space/assets/images/news/ws-tt-hackaday-collab-2026/mounted-breakout.jpg",
    "wcoll-13.jpg":
        "https://wafer.space/assets/images/news/ws-tt-hackaday-collab-2026/wirebond-done-close.jpg",
    "wh-13.jpg":
        "https://wafer.space/assets/images/products/gf180mcu-wafer-edge-1.jpg",
    "wki-07.png":
        "https://wafer.space/assets/images/news/kianv-riscv-soc/chip_top_white.png",
    "wolf-06.jpg":
        "https://asic.ethz.ch/2017/wolf_no_logo_sml.jpg",
    "wsort-05.png":
        "https://wafer.space/assets/images/news/sorting-bare-dies/robot-picking-up-die.png",
    "wsort-06.jpg":
        "https://wafer.space/assets/images/news/sorting-bare-dies/wafer-progress-0.jpg",
    "wsort-10.jpg":
        "https://wafer.space/assets/images/news/sorting-bare-dies/wafer-progress-4.jpg",
    "wtest-07.jpg":
        "https://wafer.space/assets/images/news/testing-dies/tt-prototype-chip-under-test.jpg",
    "wtest-08.jpg":
        "https://wafer.space/assets/images/news/testing-dies/ws-prototype-breadboard.jpg",
    # New images in the six-stop edition.
    "bas-01.jpg":
        "https://asic.ethz.ch/2024/basilisk_chip.jpg",
    "bas-04.jpg":
        "https://asic.ethz.ch/2024/basilisk_layout_sml.jpg",
    "c17-07.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/8/8f/Skyline_Val%C3%A8ncia.jpg",
    "cam-07.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/5/5a/Cambridge_-_King%27s_College_-_View_from_Great_St_Mary.jpg",
    "flam-01.jpg":
        "https://asic.ethz.ch/2025/flamingo_die.jpg",
    "flam-04.jpg":
        "https://asic.ethz.ch/2025/flamingo.jpg",
    "jp-2011.png":
        "https://raw.githubusercontent.com/ishi-kai/OpenSourceSiliconMagazine/142b84b298ee5e7402eea36babec51c444aaf0f8/Vol.1/book/images/90-epi/measure.png",
    "lc-m2.jpg":
        "https://lowrisc.org/wp-content/uploads/2025/12/cw340_hyperdebug.jpg",
    "lc-m3.jpg":
        "https://lowrisc.org/wp-content/uploads/2025/12/shield.jpg",
    "ld-m2.jpg":
        "https://lowrisc.org/wp-content/uploads/2024/11/OT-ES-Triptych-2-RELEASED-1.jpg",
    "ld-m3.jpg":
        "https://lowrisc.org/wp-content/uploads/2024/11/2024-01-30-Team-Photograph.jpg",
    "lo22-00.png":
        "https://lowrisc.org/wp-content/uploads/2026/03/6b6cUfEMUcXHJLu.png",
    "lt-12.png":
        "https://lowrisc.org/wp-content/uploads/2024/05/silicon_hu4b2861fa5fa60a78493b7fe668e40391_2184605_2000x0_resize_box_2.png",
    "lt-m0.png":
        "https://lowrisc.org/wp-content/uploads/2026/01/earl_grey.png",
    "ltwo-00.jpg":
        "https://lowrisc.org/wp-content/uploads/2025/05/43A0392-scaled-1.jpg",
    "lw-57.jpg":
        "https://lowrisc.org/wp-content/uploads/2026/04/PXL_20260414_080558235-scaled.jpg",
    "lw-84.jpg":
        "https://lowrisc.org/wp-content/uploads/2024/06/Rob-Mullins.bak-scaled.jpg",
    "lw-87.jpg":
        "https://lowrisc.org/wp-content/uploads/2024/06/Gavin-Ferris.bak.jpg",
    "lx-02.png":
        "https://lowrisc.org/wp-content/uploads/2024/11/IMG_4014_transparent-edits-scaled.png",
    "mv-02.jpg":
        "https://www.mattvenn.net/matt_photo.jpg",
    "oa-03.jpg":
        "https://openhwfoundation.org/wp-content/uploads/2026/05/EF-at-ocx.jpg",
    "od-01.png":
        "https://docs.openhwgroup.org/projects/core-v-mcu-devkit-user-manual/en/latest/_images/20230829_Core-V-Dev-Kit-Render-top.png",
    "od-02.png":
        "https://docs.openhwgroup.org/projects/core-v-mcu-devkit-user-manual/en/latest/_images/20230829_Core-V-Dev-Kit-Render-GG-Main.png",
    "oo-00.jpg":
        "https://openhwfoundation.org/wp-content/uploads/2026/06/rvo.jpeg",
    "op-11.jpg":
        "https://openhwfoundation.org/wp-content/uploads/2026/05/ocxteam.jpeg",
    "op-13.jpg":
        "https://openhwfoundation.org/wp-content/uploads/2026/05/Open-Chain-2026.jpeg",
    "op-14.jpg":
        "https://openhwfoundation.org/wp-content/uploads/2026/05/LatchUp-2026.jpeg",
    "op-16.jpg":
        "https://openhwfoundation.org/wp-content/uploads/2026/05/1774350980193.jpeg",
    "orick-44.webp":
        "https://riscv.org/wp-content/uploads/2024/11/Rick_OConnor-sq-300x300-1.webp",
    "orvo-04.jpg":
        "https://riscvottawa.ca/people/mike-thompson.jpg",
    "ott-07.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/a/ab/Skyline_view_of_Downtown_Ottawa_from_Parliament_Hill_-_July_2010.jpg",
    "ov-00.png":
        "https://docs.openhwgroup.org/projects/core-v-verif/en/latest/_images/ri5cy_tb.png",
    "pg-12.jpg":
        "https://pulp-platform.org/img/gallery/efclsummer2024/audience.jpg",
    "t116-12.jpg":
        "https://tinytapeout.com/news/vensa-sg-nov-dec-2026/images/7.jpg",
    "t119-03.jpg":
        "https://tinytapeout.com/news/ieee-guatemala/images/pat.jpg",
    "t123-02.jpg":
        "https://tinytapeout.com/news/chipathon-rtu/images/matt.jpg",
    "t123-04.jpg":
        "https://tinytapeout.com/news/chipathon-rtu/images/b.jpg",
    "t123-07.jpg":
        "https://tinytapeout.com/news/chipathon-rtu/images/e.jpg",
    "t123-08.jpg":
        "https://tinytapeout.com/news/chipathon-rtu/images/f.jpg",
    "team-00.jpg":
        "https://pulp-platform.org/img/team/luca2.jpeg",
    "team-01.jpg":
        "https://pulp-platform.org/img/team/davide3.jpeg",
    "tkit-07.jpg":
        "https://tinytapeout.com/news/tt-lending-library/images/7segment-pmod.jpg",
    "tr-01.jpg":
        "https://tinytapeout.com/news/2025-review/images/header.jpeg",
    "w11-00.png":
        "https://wafer.space/assets/images/news/3v3-sram/sram-3v3-render.png",
    "w11-09.png":
        "https://wafer.space/assets/images/news/3v3-sram/sram_testbench.png",
    "w14-10.png":
        "https://wafer.space/assets/images/news/testing-dies/tester-results-1.png",
    "w19-05.jpg":
        "https://wafer.space/assets/images/slots/0p5x0p5_gelpack.jpg",
    "w25-10.jpg":
        "https://wafer.space/assets/images/news/chip-on-board-progress/die-glueing-to-cob.jpg",
    "w25-14.jpg":
        "https://wafer.space/assets/images/news/chip-on-board-progress/cob-bonded-top-view.jpg",
    "wsort-08.jpg":
        "https://wafer.space/assets/images/news/sorting-bare-dies/wafer-progress-2.jpg",
    # Images from the eight additional profiles.
    "a7-5.jpg":
        "https://static-prod-eu-west-1.campusgroups.com/upload/auc/2026/image_upload_300273004_231014_5253_copy_1jpg_65d3589d-6451-4f88-bee6-7b7fedf769c2_102110652.jpeg",
    "b10-8.jpg":
        "https://www2.eecs.berkeley.edu/Faculty/Photos/Fullsize/asanovic.jpg",
    "b4-2.jpg":
        "https://bwrc.berkeley.edu/sites/default/files/styles/openberkeley_widgets_spotlight_full/public/general/img_0229.jpg?itok=fWkJZXul&c=429a6638bd8e2fb66814a6856b5bda38",
    "b4-3.png":
        "https://bwrc.berkeley.edu/sites/default/files/styles/openberkeley_widgets_spotlight_full/public/general/screenshot_2026-09-22_at_9.09.01_pm.png?itok=pXeUnRde",
    "b4-7.jpg":
        "https://bwrc.berkeley.edu/sites/default/files/styles/openberkeley_widgets_spotlight_full/public/general/wireless-25yr-anniversary-dschmitz-240223-7270.jpg?itok=5kWMhJvg",
    "b5-0.png":
        "https://fires.im/assets/images/firesim_env.png",
    "beijing.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/thumb/5/58/Views_of_Beijing_from_Jingshan_Park.jpg/3840px-Views_of_Beijing_from_Jingshan_Park.jpg",
    "ber-20.jpg":
        "https://fires.im/isca22-slides-pdf/02_chipyard_basics.pdf",
    "ber-5.png":
        "https://fires.im/isca22-slides-pdf/02_chipyard_basics.pdf",
    "ber-6.png":
        "https://fires.im/isca22-slides-pdf/02_chipyard_basics.pdf",
    "ber-7.png":
        "https://fires.im/isca22-slides-pdf/02_chipyard_basics.pdf",
    "berkeley.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/d/d2/View_of_the_Berkeley_and_San_Francisco_Bay_from_Sather_Tower_(The_Campanile)_in_UC_Berkeley.jpg",
    "c1-3.png":
        "https://engineering.berkeley.edu/wp-content/uploads/2021/06/Layout.png",
    "ca1-0.png":
        "https://www.aucegypt.edu/sites/default/files/2021-10/mshalan.png",
    "cairo.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/thumb/8/8c/Cairo_tower_view.jpg/3840px-Cairo_tower_view.jpg",
    "ch1-1.jpg":
        "https://ac3e.usm.cl/sites/default/files/styles/ac3e_hero/public/2026-12/Foto%2023-11-26%2C%204%2013%2000%20pm.jpg?itok=4DrBUeZK",
    "ch10-1.webp":
        "https://ac3e.usm.cl/sites/default/files/styles/ac3e_portrait/public/2026-11/jorge-marin.png.webp?itok=CrbSs9UO",
    "ch11-1.webp":
        "https://ac3e.usm.cl/sites/default/files/styles/ac3e_portrait/public/2026-11/christian-rojas.png.webp?itok=RyExtOiv",
    "ch5-0.jpg":
        "https://riscv.org/wp-content/uploads/2024/10/DSC_0099-2-scaled-1.jpg",
    "ch6-1.jpg":
        "https://ac3e.usm.cl/sites/default/files/styles/ac3e_hero/public/wp/2026/07/WhatsApp-Image-2026-07-28-at-13.59.39.jpeg?itok=pGPTlwma",
    "ch7-1.jpg":
        "https://ac3e.usm.cl/sites/default/files/styles/ac3e_hero/public/wp/2024/07/Foto-12-12-23-14-56-01-scaled.jpg?itok=ZT1Zq6-H",
    "ch9-1.png":
        "https://ac3e.usm.cl/sites/default/files/styles/ac3e_hero/public/wp/2022/01/seminario_herramientas.png?itok=chLpgTgC",
    "chennai.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/thumb/7/72/Chennai-Skyline-from-Mount.jpg/3840px-Chennai-Skyline-from-Mount.jpg",
    "css-5.jpg":
        "https://eie.pucv.cl/wp-content/uploads/2026/04/IMG_5715-1-scaled.jpg",
    "f26-1.jpg":
        "https://fossi-foundation.org/orconf/2026/orconf_2026_group_photo.jpg?w=640&nf_resize=fit",
    "fp-2.jpg":
        "https://fossi-foundation.org/downunderflow/Down-Underflow-2026-Sponsorship-Prospectus.pdf",
    "fp-4.jpg":
        "https://fossi-foundation.org/downunderflow/Down-Underflow-2026-Sponsorship-Prospectus.pdf",
    "fp-5.jpg":
        "https://fossi-foundation.org/downunderflow/Down-Underflow-2026-Sponsorship-Prospectus.pdf",
    "fp-7.jpg":
        "https://fossi-foundation.org/downunderflow/Down-Underflow-2026-Sponsorship-Prospectus.pdf",
    "fr4-1.jpg":
        "https://fossi-foundation.org/blog/2017-09-14-orconf_2017_roundup/orconf-2017-group-photo.jpg",
    "frankfurt-oder.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/5/59/01_Luftbild_Frankfurt_oder_Slubice_09072011.jpg",
    "ft2-10.jpg":
        "https://fossi-foundation.org/about-us/people/MohamedGaber.jpg",
    "ft2-3.jpg":
        "https://fossi-foundation.org/about-us/people/JuliusBaxter.jpg",
    "ft2-7.jpg":
        "https://fossi-foundation.org/about-us/people/OlofKindgren.jpg",
    "i5-10.jpg":
        "https://www.ihp-microelectronics.com/fileadmin/_processed_/a/1/csm_2025-07-07_FSiC_Networking_122a3fa49b.jpg",
    "i5-8.jpg":
        "https://www.ihp-microelectronics.com/fileadmin/_processed_/a/6/csm_2025-07-07_FSiC_Vortrag_0b3fd37351.jpg",
    "i7-6.jpg":
        "https://www.ihp-microelectronics.com/fileadmin/images/header/Ihpfront-history-1920.jpg",
    "ihpa-10.png":
        "https://www.ihp-microelectronics.com/fileadmin/images/news/2026/fig1_chiplet_studio_3d2d__1_.png",
    "ihpa-8.jpg":
        "https://www.ihp-microelectronics.com/fileadmin/_processed_/8/8/csm_ADK_Research_Group_-_IHP_7760333ace.jpg",
    "ihpd-6.jpg":
        "https://www.ihp-microelectronics.com/fileadmin/_processed_/d/c/csm_Chip10_42a6aeabea.jpg",
    "ihpd-8.png":
        "https://www.ihp-microelectronics.com/fileadmin/images/SG13G2.png",
    "ihpp-7.jpg":
        "https://www.ihp-microelectronics.com/fileadmin/images/about-us/DJI_0789.JPG",
    "ipht-6.jpg":
        "https://www.ihp-microelectronics.com/fileadmin/user_upload/180315_IHP_Ffo27.jpg",
    "mod1-4.png":
        "https://silicon-sprint-auc.readthedocs.io/en/latest/_images/floorplan.png",
    "mod2-2.png":
        "https://silicon-sprint-auc.readthedocs.io/en/latest/_images/Placement_Density_heat_map.png",
    "mod2-6.png":
        "https://silicon-sprint-auc.readthedocs.io/en/latest/_images/Global_Placement_state.png",
    "mod3-4.png":
        "https://silicon-sprint-auc.readthedocs.io/en/latest/_images/Solution2_Layer_Jumping.png",
    "mod4-8.webp":
        "https://silicon-sprint-auc.readthedocs.io/en/latest/_images/LVS.webp",
    "mod5-0.png":
        "https://silicon-sprint-auc.readthedocs.io/en/latest/_images/user_project_wrapper.png",
    "mod5-6.webp":
        "https://silicon-sprint-auc.readthedocs.io/en/latest/_images/user_project_layout.webp",
    "mod6-2.png":
        "https://silicon-sprint-auc.readthedocs.io/en/latest/_images/floorplan_3x4.svg",
    "o1-8.webp":
        "https://today.ucsd.edu/news_uploads/_webp/2021728-Kahng_Andrew_705x_.jpg_webp_91872ddeba7f56b5526a1f82f75cff9b.webp",
    "oc-5.webp":
        "https://openroad.readthedocs.io/en/latest/_images/ibex_floorplan.webp",
    "oc-6.webp":
        "https://openroad.readthedocs.io/en/latest/_images/ariane133_mpl2.webp",
    "oc-7.webp":
        "https://openroad.readthedocs.io/en/latest/_images/pl_congestion.webp",
    "opg2-2.jpg":
        "https://openroad.org/_astro/chiffre_chip.DF8fJjWf.jpg",
    "opg2-5.jpg":
        "https://openroad.org/_astro/hati_chip.CrheBk_8.jpg",
    "orh-2.jpg":
        "https://openroad.org/_astro/eth-chips.kRmf-e5j.jpg",
    "ort-3.webp":
        "https://openroad-flow-scripts.readthedocs.io/en/latest/_images/ibex_clock_tree.webp",
    "ort-4.webp":
        "https://openroad-flow-scripts.readthedocs.io/en/latest/_images/placement_heatmap.webp",
    "ort-9.png":
        "https://openroad-flow-scripts.readthedocs.io/en/latest/_images/ruler_tool.png",
    "osd-8.webp":
        "https://today.ucsd.edu/news_uploads/_webp/Andrew-Kahng-OpenROAD-design_.jpg_webp_91872ddeba7f56b5526a1f82f75cff9b.webp",
    "rac3-4.webp":
        "https://wafer.space/ws-run1/renders/GD03_full.webp",
    "sa-2.png":
        "https://shakti.org.in/img/moushik1.png",
    "sa-3.jpg":
        "https://shakti.org.in/img/processors/risecreek.jpg",
    "sa-4.jpg":
        "https://shakti.org.in/img/processors/rimo.jpg",
    "san-diego-leonardi.jpg":
        "https://images.pexels.com/photos/18353678/pexels-photo-18353678.jpeg",
    "sg-1.jpg":
        "https://shakti.org.in/img/team/IMG_0233-min.jpg",
    "sg-11.jpg":
        "https://shakti.org.in/img/team/team4.jpeg",
    "sg-13.jpg":
        "https://shakti.org.in/img/team/team_twitter2.jpeg",
    "sg-5.jpg":
        "https://shakti.org.in/img/team/team7.jpeg",
    "sg-9.jpg":
        "https://shakti.org.in/img/team/team5.jpeg",
    "shm-2.jpg":
        "https://www.iitm.ac.in/sites/default/files/styles/img_m4/public/pressrelease24_09_2020_16_51.jpg?itok=CJ52rCZi",
    "si1-2.jpg":
        "https://www.iitm.ac.in/sites/default/files/styles/img_m4/public/happenings/press_release/pressrelease11_02_2025_15_18.jpg?itok=EXY_3r83",
    "sydney.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/thumb/4/4a/Aerial_views_of_Sydney_CBD%2C_2023%2C_01.jpg/3840px-Aerial_views_of_Sydney_CBD%2C_2023%2C_01.jpg",
    "valparaiso.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/a/a9/La_ciudad_de_Valpara%C3%ADso_desde_el_Cerro_Artiller%C3%ADa%2C_Chile_2019.jpg",
    "x7-2.png":
        "https://www.ict.ac.cn/xwgg/jssxw/202607/W020260706429942443308.png",
    "xian-0.png":
        "https://docs.xiangshan.cc/zh-cn/latest/figs/tapeout/yqh-layout.png",
    "xian-10.jpg":
        "https://docs.xiangshan.cc/zh-cn/latest/figs/tapeout/kmh2-spacemit-v100-server.jpg",
    "xian-2.png":
        "https://docs.xiangshan.cc/zh-cn/latest/figs/tapeout/yqh-board.jpg",
    "xian-3.png":
        "https://docs.xiangshan.cc/zh-cn/latest/figs/tapeout/yqh-boot.png",
    "xian-4.png":
        "https://docs.xiangshan.cc/zh-cn/latest/figs/tapeout/nh2-layout.png",
    "xian-6.png":
        "https://docs.xiangshan.cc/zh-cn/latest/figs/tapeout/nh3-inno-f3-module.png",
    "xian-7.png":
        "https://docs.xiangshan.cc/zh-cn/latest/figs/tapeout/nh5-layout.png",
    "xian-9.jpg":
        "https://docs.xiangshan.cc/zh-cn/latest/figs/tapeout/kmh2-spacemit-v100-chip.jpg",
    "xs-41.jpg":
        "https://tutorial.xiangshan.cc/isca25/slides/20250621-ISCA25-1-Introduction-XiangShan.pdf",
    # Immutable source revisions for the XiangShan and Silicon Sprint documentation.
    "mod1-4-src.png":
        "https://raw.githubusercontent.com/basemhesham/Silicon-Sprint-AUC/a9bd33a61c4440838338fa7fbc03d71d6cab99b8/docs/figures/floorplan.png",
    "mod2-2-src.png":
        "https://raw.githubusercontent.com/basemhesham/Silicon-Sprint-AUC/a9bd33a61c4440838338fa7fbc03d71d6cab99b8/docs/figures/Placement_Density_heat_map.png",
    "mod2-6-src.png":
        "https://raw.githubusercontent.com/basemhesham/Silicon-Sprint-AUC/a9bd33a61c4440838338fa7fbc03d71d6cab99b8/docs/figures/Global_Placement_state.png",
    "mod3-4-src.png":
        "https://raw.githubusercontent.com/basemhesham/Silicon-Sprint-AUC/a9bd33a61c4440838338fa7fbc03d71d6cab99b8/docs/figures/Solution2_Layer_Jumping.png",
    "mod4-8-src.webp":
        "https://raw.githubusercontent.com/basemhesham/Silicon-Sprint-AUC/a9bd33a61c4440838338fa7fbc03d71d6cab99b8/docs/figures/LVS.webp",
    "mod5-0-src.png":
        "https://raw.githubusercontent.com/basemhesham/Silicon-Sprint-AUC/a9bd33a61c4440838338fa7fbc03d71d6cab99b8/docs/figures/user_project_wrapper.png",
    "mod5-6-src.webp":
        "https://raw.githubusercontent.com/basemhesham/Silicon-Sprint-AUC/a9bd33a61c4440838338fa7fbc03d71d6cab99b8/docs/figures/user_project_layout.webp",
    "mod6-2-src.png":
        "https://raw.githubusercontent.com/basemhesham/Silicon-Sprint-AUC/a9bd33a61c4440838338fa7fbc03d71d6cab99b8/docs/figures/floorplan_3x4.svg",
    "xian-0-src.png":
        "https://raw.githubusercontent.com/OpenXiangShan/XiangShan-doc/a27b39e60b306c41dca9fbae991a9e02284a14ff/docs/figs/tapeout/yqh-layout.png",
    "xian-10-src.jpg":
        "https://raw.githubusercontent.com/OpenXiangShan/XiangShan-doc/a27b39e60b306c41dca9fbae991a9e02284a14ff/docs/blog/posts/figs/biweekly-99/server.jpg",
    "xian-2-src.png":
        "https://raw.githubusercontent.com/OpenXiangShan/XiangShan-doc/a27b39e60b306c41dca9fbae991a9e02284a14ff/docs/figs/tapeout/yqh-board.jpg",
    "xian-3-src.png":
        "https://raw.githubusercontent.com/OpenXiangShan/XiangShan-doc/a27b39e60b306c41dca9fbae991a9e02284a14ff/docs/figs/tapeout/yqh-boot.png",
    "xian-4-src.png":
        "https://raw.githubusercontent.com/OpenXiangShan/XiangShan-doc/a27b39e60b306c41dca9fbae991a9e02284a14ff/docs/figs/tapeout/nh2-layout.png",
    "xian-6-src.png":
        "https://raw.githubusercontent.com/OpenXiangShan/XiangShan-doc/a27b39e60b306c41dca9fbae991a9e02284a14ff/docs/figs/tapeout/nh3-inno-f3-module.png",
    "xian-7-src.png":
        "https://raw.githubusercontent.com/OpenXiangShan/XiangShan-doc/a27b39e60b306c41dca9fbae991a9e02284a14ff/docs/figs/tapeout/nh5-layout.png",
    "xian-9-src.jpg":
        "https://raw.githubusercontent.com/OpenXiangShan/XiangShan-doc/a27b39e60b306c41dca9fbae991a9e02284a14ff/docs/blog/posts/figs/biweekly-99/v100.jpg",
}
TOUR_FIGURES = {
    "xian-2-src.png": {
        "method": "orientation",
        "pins": [
            "323883b1b03a874d44387bd00fc6e852fe73b3031c048af3b19e94f088763310"
        ]
    },
    "mod6-2-src.png": {
        "method": "openframe",
        "pins": [
            "807b942d24db545c7805f8d83bc8d8714f40efff77aae4adb06f0495c8965a22"
        ]
    },
    "ber-7.png": {
        "method": "pdf",
        "pins": [
            "82ea013b1572462f6e06e002df6b6afe6a15c1f4c87ab93a820c696cab3df00f"
        ],
        "page": 7,
        "object": "/Im8"
    },
    "ber-5.png": {
        "method": "pdf",
        "pins": [
            "82ea013b1572462f6e06e002df6b6afe6a15c1f4c87ab93a820c696cab3df00f"
        ],
        "page": 3,
        "object": "/Im6"
    },
    "ber-6.png": {
        "method": "pdf",
        "pins": [
            "82ea013b1572462f6e06e002df6b6afe6a15c1f4c87ab93a820c696cab3df00f"
        ],
        "page": 7,
        "object": "/Im7"
    },
    "ber-20.jpg": {
        "method": "pdf",
        "pins": [
            "82ea013b1572462f6e06e002df6b6afe6a15c1f4c87ab93a820c696cab3df00f"
        ],
        "page": 37,
        "object": "/Im23"
    },
    "fp-2.jpg": {
        "method": "pdf",
        "pins": [
            "33dd64971a37b3d7474fec3b3dece77b02991265b8e9606ec8df55fcc624fbd4"
        ],
        "page": 3,
        "object": "/Image7"
    },
    "fp-4.jpg": {
        "method": "pdf",
        "pins": [
            "33dd64971a37b3d7474fec3b3dece77b02991265b8e9606ec8df55fcc624fbd4"
        ],
        "page": 16,
        "object": "/Image12"
    },
    "fp-5.jpg": {
        "method": "pdf",
        "pins": [
            "33dd64971a37b3d7474fec3b3dece77b02991265b8e9606ec8df55fcc624fbd4"
        ],
        "page": 16,
        "object": "/Image13"
    },
    "fp-7.jpg": {
        "method": "pdf",
        "pins": [
            "33dd64971a37b3d7474fec3b3dece77b02991265b8e9606ec8df55fcc624fbd4"
        ],
        "page": 16,
        "object": "/Image15"
    },
    "xian-2.png": {
        "method": "orientation",
        "pins": [
            "8bcecfae20f027ee40af0888dc5c865560dcdbb4c40aea4f8ea81299c1ef5492"
        ]
    },
    "xs-41.jpg": {
        "method": "pdf",
        "pins": [
            "7d9ca5c18931ba12d315536fbc679dc8745225c9e7b6dd6c0d45835e73d6b93d"
        ],
        "page": 19,
        "object": "/Image319"
    },
    "mod2-6.png": {
        "method": "png",
        "pins": [
            "90aa7d56d69618212f86a4edace6a229b0b811ae72a5819b15a3377661237138",
            "b5a0810ed95ff4c0e8b64e41e1b867b3c60aa45c94f2a47ccc3837d5b3aba654"
        ]
    },
    "mod6-2.png": {
        "method": "openframe",
        "pins": [
            "807b942d24db545c7805f8d83bc8d8714f40efff77aae4adb06f0495c8965a22"
        ]
    },
    "mod1-4.png": {
        "method": "png",
        "pins": [
            "10364e254b57a0f4f0fd5b55199f8878502ea1905298741e19f0d0b9bff38d5c",
            "234f49cb6b83436c20bba31541c5297e6faf7fb339ae0d422c42a42099a4422a"
        ]
    },
    "mod2-2.png": {
        "method": "png",
        "pins": [
            "ee8ff2a72f1bbb8caee1d65fdac1bee04b2ef5282b48cb5cb14b698c151facce",
            "766a24b55e55fc4ea951a104b7321aba2fe952ed9176781ed5124703c2ed43ae"
        ]
    },
    "mod5-0.png": {
        "method": "png",
        "pins": [
            "1639216ffb2aa376c0649b1bd3adf334138e79060430fbc3a08fbd62f8d02b5d",
            "92e6ee46a45f701e6e5b55b24e7c2eaeaf2757fc9fcc15404822f201122706a4"
        ]
    }
}
# The initial review commit cited the university redirect for the same pinned photo.
AUC_ORIGINAL = "https://auc-connect.aucegypt.edu/upload/auc/2026/image_upload_300273004_231014_5253_copy_1jpg_65d3589d-6451-4f88-bee6-7b7fedf769c2_102110652.jpeg"
TOUR_URLS = frozenset(TOUR_FILES.values()) | {ISHI_SLIDES, OPENHW_SLIDES, AUC_ORIGINAL}

# The university newspaper permits this credited photograph. Pin only that file.
USP_JPEG = "https://jornal.usp.br/wp-content/uploads/2026/12/20261207_00_placa_programacao_poodletoy_usp.jpg"
USP_PAGE = "https://jornal.usp.br/universidade/placa-de-programacao-desenvolvida-na-usp-com-tecnologia-nacional-pode-ter-aplicacao-industrial-e-educacional/"
USP_SHA = "c9a8fe8b2a5f8fe5f64b5c263d084ee83754ea56b43e269b99a3eee9d8399575"
# A single approved public portrait. A profile URL can return different
# bytes later, so the ordinary hash and no-redirect checks still apply.
EDITOR_PHOTO = "https://avatars.githubusercontent.com/u/13957314?v=4"
CDN = "release-assets.githubusercontent.com"
MIB = 1024 * 1024
FIRST_LIMIT = 64 * MIB
WEB_LIMIT = 16 * MIB
VERSION = r"(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)"
SLUG = r"[a-z0-9][a-z0-9_-]{0,79}"
IMAGE = SLUG + r"\.(?:jpg|jpeg|png|svg)"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def tag_for(number, version):
    require(re.fullmatch(r"[0-9]{3}", number) and re.fullmatch(VERSION, version),
            "Expected a three-digit issue and a numeric MAJOR.MINOR.PATCH")
    return f"issue-{number}-assets-v{version}"


def check_tag(number, tag):
    require(tag == tag_for(number, tag.rpartition("-v")[2]), "Release tag and issue disagree")


def kind(asset, *, historical=False):
    """Preserve v1 credits for bundled originals, private inputs and upstream files."""
    first = asset.get("ownership") == "first-party" or asset.get("storage") == "github-release"
    if first or "first-party" in Path(asset["path"]).parts or "release_tag" in asset:
        require(asset.get("ownership") == "first-party" and asset.get("storage") == "github-release",
                "Incomplete first-party release identity")
        return "release"
    if asset.get("edition") == "private":
        require("download_url" not in asset, "Private inputs cannot be downloaded")
        return "private"
    if "download_url" in asset or "web" in Path(asset["path"]).parts:
        require(asset.get("ownership", "third-party") == "third-party"
                and asset.get("storage", "web") == "web", "Invalid upstream ownership")
        return "web"
    require(historical or not asset.get("source_url"),
            "External material needs a pinned download")
    require(asset.get("ownership", "first-party") == "first-party"
            and asset.get("storage", "git") == "git", "Invalid original ownership")
    return "original"


def origin(url):
    parts = urlsplit(url)
    require(parts.scheme == "https" and not parts.fragment
            and (parts.netloc in WEB_HOSTS or url in PROFILE_MEDIA or url in TOUR_URLS
                 or url in (EDITOR_PHOTO, USP_JPEG)),
            f"Unsupported public asset origin: {url}")
    return parts


def photo_windows(asset):
    """Give each local clip a safe path beside its pinned photograph."""
    views = asset.get("views", {})
    require(isinstance(views, dict), "Expected named photo windows")
    if not views:
        return
    path = Path(asset["path"])
    require(kind(asset) == "web" and path.parent.name == "web" and
            path.suffix in (".png", ".jpg", ".jpeg") and "dimensions" in asset,
            "Only verified web photographs can have windows")
    for name, view in views.items():
        box = view.get("box")
        require(re.fullmatch(SLUG, name) and type(view.get("basis")) is int and view["basis"] > 0
                and isinstance(box, list) and len(box) == 4
                and all(type(v) in (float, int) and 0 <= v <= 16384 for v in box)
                and min(box[2:]) > 0 and re.fullmatch(r"[MmLlHhVvQqCcAaZz0-9eE., +\-]+", view.get("outline", ""))
                and re.fullmatch("[a-f0-9]{64}", view.get("sha256", "")),
                f"Invalid photographic window: {name}")
        yield path.with_name(f"view-{name}.svg"), view


def matches_pin(asset, size, sha):
    """Match each byte length with its own reviewed digest. Never match on appearance."""
    if size == asset.get("size_bytes", size) and sha == asset["sha256"]:
        return True
    alt = asset.get("alternate_jpeg")
    return bool(alt and asset.get("id", "").startswith("tour-")
                and Path(asset["path"]).name in DUAL_JPEGS
                and (size, sha) == (alt["size_bytes"], alt["sha256"]))


def check_tour_file(number, asset, path):
    """Check the precise tour site, local cache slot and approved reuse."""
    url = asset["download_url"]
    licenses = {"Unsplash": "https://unsplash.com/license",
                "CC-BY-3.0": "https://creativecommons.org/licenses/by/3.0/",
                "Pexels": "https://www.pexels.com/license/",
                "CC-BY-4.0": "https://creativecommons.org/licenses/by/4.0/",
                "CC-BY-SA-4.0": "https://creativecommons.org/licenses/by-sa/4.0/"}
    if asset.get("license") in licenses:
        require(asset["license_url"] == licenses[asset["license"]] and asset.get("modifications"),
                "Check the city license and crop credit")
    require(number in ("000", "123", "999") and path.parts[3:5] == ("tour", "web")
            and asset["id"] == "tour-" + path.stem and asset.get("creator")
            and asset.get("credit_text") and asset.get("license") and asset.get("accessed")
            and (asset["license"] in ("CC0-1.0", "Public domain", *licenses) or asset.get("permission", "").strip())
            and type(asset.get("size_bytes")) is int and 0 < asset["size_bytes"] <= WEB_LIMIT,
            "Check the World Tour placement and permission")
    dimensions = asset.get("dimensions")
    # The historical four-stop edition used this 9280-pixel microscope photograph.
    limit = {"idie-03.jpg": 9280, "skyline-pulp.jpg": 8640}.get(path.name, 8192)
    require(isinstance(dimensions, list) and len(dimensions) == 2
            and all(type(i) is int and 0 < i <= limit for i in dimensions),
            "Check tour dimensions")
    if "poster_crop" in asset:
        x, y, w, h = asset["poster_crop"]
        require(asset["tour_offset"] == 0 and all(type(v) is int and v >= 0 for v in (x, y, w, h))
                and 3*w == 2*h and w >= 1985 and x+w <= dimensions[0] and y+h <= dimensions[1],
                "Check the full-bleed crop, bounds and minimum density")
    if asset.get("tour_offset", 0) > 0:
        require(asset.get("permission", "").strip(), "Missing World Tour editorial permission")
    if "alternate_jpeg" in asset:
        alt = asset["alternate_jpeg"]
        require(path.name in DUAL_JPEGS and url.startswith("https://lowrisc.org/wp-content/")
                and isinstance(alt, dict) and type(alt.get("size_bytes")) is int
                and 0 < alt["size_bytes"] <= WEB_LIMIT
                and re.fullmatch("[0-9a-f]{64}", alt.get("sha256", ""))
                and alt["sha256"] != asset["sha256"], "Invalid lowRISC JPEG pin")
    require(asset.get("tour_figure") == TOUR_FIGURES.get(path.name), "Check the pinned figure recipe")
    if url == AUC_ORIGINAL:
        require(path.name == "a7-5.jpg" and "extract" not in asset
                and asset["sha256"] == "6b6d3da1e0d80d79039a3ad65eb2b71973c8098bd12d93975323eb97bd2de7a4",
                "Check the original AUC campus photograph")
    elif url == OPENHW_SLIDES:
        require(path.name == "rick12-277.png" and asset.get("extract") == OPENHW_FIGURE
                and asset["source_url"] == url + "#page=12", "Check the OpenHW slide figure")
    elif url == ISHI_SLIDES:
        spec = asset.get("extract", {})
        page, obj = spec.get("page"), spec.get("object")
        require(type(page) is int and type(obj) is int and obj in ISHI_IMAGES.get(page, ())
                and path.name == f"slide-{page}-{obj}.jpg" and spec.get("pdf_sha256") == ISHI_DIGEST
                and asset["source_url"] == f"{url}#page={page}", "Check ISHI-KAI source and image number")
    else:
        require(TOUR_FILES.get(path.name) == url and "extract" not in asset, "Check the tour image source")
    return WEB_LIMIT


def check_download(number, asset):
    """Check both permission and exact destination before any network or cache I/O."""
    mode = kind(asset)
    path = Path(asset["path"])
    name = asset["id"]
    require(mode in ("web", "release") and asset.get("edition", "public") == "public"
            and asset.get("rights_status") == "cleared"
            and asset.get("repository_and_pdf") is True and asset.get("source_url")
            and re.fullmatch("[0-9a-f]{64}", asset.get("sha256", ""))
            and len(path.parts) == 6 and path.parts[:3] == ("issues", number, "assets")
            and re.fullmatch(SLUG, path.parts[3])
            and asset["path"] == path.as_posix(), f"Invalid public download record: {name}")
    if "tour_figure" in asset:
        require(mode == "web" and path.parts[3:5] == ("tour", "web") and path.name in TOUR_FIGURES,
                "Only named World Tour files have figure recipes")
    if "alternate_jpeg" in asset:
        require(mode == "web" and path.parts[3] == "tour", "Only approved tour photos allow a second pin")
    if mode == "web":
        url = asset["download_url"]
        origin(url)
        if path.parts[3] == "tour" or name.startswith("tour-") or url in TOUR_URLS:
            return check_tour_file(number, asset, path)
        if name == "brief-usp" or url == USP_JPEG:
            require(name == "brief-usp" and url == USP_JPEG
                    and asset["path"] == f"issues/{number}/assets/briefs/web/poodle-toy.jpg"
                    and asset["source_url"] == USP_PAGE and asset["sha256"] == USP_SHA
                    and asset.get("dimensions") == [1200, 630] and asset.get("size_bytes") == 64655
                    and asset.get("credit_text") == "Daniela Gonçalves / USP Imagens / Jornal da USP"
                    and asset.get("permission", "").strip(), "Check the USP workshop photograph")
        if name == "editor-yuchi" or url == EDITOR_PHOTO:
            require(name == "editor-yuchi" and url == EDITOR_PHOTO
                    and asset["path"] == f"issues/{number}/assets/people/web/yuchi-miao.jpg"
                    and asset["source_url"] == "https://github.com/maksyuki"
                    and asset.get("credit_text") == "@maksyuki"
                    and asset.get("permission", "").strip() and asset.get("license")
                    and asset.get("dimensions") == [460, 460]
                    and type(asset.get("size_bytes")) is int and 0 < asset["size_bytes"] <= WEB_LIMIT,
                    "Check the approved editorial portrait")
        if "dimensions" in asset:
            require(len(asset["dimensions"]) == 2 and all(type(i) is int and 0 < i <= 8192
                    for i in asset["dimensions"]), f"Invalid image dimensions: {name}")
        if "views" in asset:
            list(photo_windows(asset))
        if url in PROFILE_MEDIA:
            require(PROFILE_MEDIA[url] == (name, "/".join(path.parts[3:]))
                    and asset.get("permission", "").strip() and asset.get("license")
                    and asset.get("credit_text") and asset.get("creator")
                    and type(asset.get("size_bytes")) is int and 0 < asset["size_bytes"] <= WEB_LIMIT
                    and len(asset.get("dimensions", [])) == 2
                    and all(type(i) is int and 0 < i <= 4096 for i in asset["dimensions"]),
                    f"Check the approved profile artwork and credit for {name}")
        else:
            require(name not in {item[0] for item in PROFILE_MEDIA.values()}
                    and path.parent.name == "web"
                    and (path.suffix.lower() in (".jpg", ".jpeg", ".png")
                         or path.as_posix() == f"issues/{number}/assets/spacemit/web/Apache-2.0.license"),
                    f"Invalid web input path: {name}")
        if url.endswith(".pdf") and url in PROFILE_MEDIA:
            spec = asset.get("extract")
            require(isinstance(spec, dict) and spec.get("page") == 3 and spec.get("object") == "/X1"
                    and re.fullmatch("[a-f0-9]{64}", spec.get("pdf_sha256", "")),
                    f"Expected a pinned English brief for {name}")
        else:
            require("extract" not in asset, f"Unsupported document extraction for {name}")
        return WEB_LIMIT

    tag = asset["release_tag"]
    check_tag(number, tag)
    require(path.parent.name == "first-party" and re.fullmatch(IMAGE, path.name)
            and re.fullmatch(SLUG, name)
            and asset["source_url"] == f"{RELEASES}/tag/{tag}"
            and asset.get("download_url") == f"{RELEASES}/download/{tag}/{path.name}",
            f"Expected an exact {REPO} release URL and filename for {name}")
    require(type(asset.get("size_bytes")) is int and 0 < asset["size_bytes"] <= FIRST_LIMIT,
            f"Invalid size for {name}, maximum 64 MiB")
    require(all(isinstance(asset.get(k), str) and asset[k].strip() for k in
                ("creator", "credit_text", "license", "title", "modifications", "accessed"))
            and isinstance(asset.get("license_url"), str)
            and urlsplit(asset["license_url"]).scheme == "https"
            and urlsplit(asset["license_url"]).hostname
            and asset.get("used_in") and isinstance(asset["used_in"], list)
            and all(isinstance(s, str) and s.strip() for s in asset["used_in"]),
            f"Incomplete release attribution: {name}")
    date.fromisoformat(asset["accessed"])
    return asset["size_bytes"]
