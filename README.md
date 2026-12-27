# DeepSqueak v3: Using Machine Vision to Accelerate Bioacoustics Research

## About this fork

This is Leonardo Lara-Valderrábano's fork of [DeepSqueak](https://github.com/DrCoffey/DeepSqueak), a MATLAB application for ultrasonic vocalization (USV) detection, review and analysis. Leonardo is a named contributor in the upstream project copyright; the original developers, [publication](https://www.nature.com/articles/s41386-018-0303-6) and [BSD 3-Clause license](LICENSE) remain credited here. This fork is based on v3 and is not a claim to the latest upstream release.

**Start here:** follow the [bundled mouse and rat example walkthrough](#try-the-bundled-example) below to review existing detections, listen to slowed calls and practise manual curation on a copy of the detection file.

**Verified workflow:** the fork's [short-call playback safeguards](https://github.com/leonardolv/DeepSqueak/pull/2) passed all six focused [MATLAB R2024b + Signal Processing Toolbox regression tests](https://github.com/leonardolv/DeepSqueak/actions/runs/50884570764), using synthetic audio. These checks cover playback preparation, selection and rate validation, and do not establish detector accuracy, physical audio playback or full interactive desktop compatibility.

[![Version](https://camo.githubusercontent.com/2c8911863c44b5f1bde8f97aae78bb31142c56d5b238adafb7ff906792166e42/68747470733a2f2f696d672e736869656c64732e696f2f62616467652f56657273696f6e2d332e302d73756363657373)](https://camo.githubusercontent.com/2c8911863c44b5f1bde8f97aae78bb31142c56d5b238adafb7ff906792166e42/68747470733a2f2f696d672e736869656c64732e696f2f62616467652f56657273696f6e2d332e302d73756363657373)
[![Manuscript](https://camo.githubusercontent.com/6306d37523298ae46d57fa6b2a51830975025ecb7237c361f0afcf14b0e41da9/68747470733a2f2f696d672e736869656c64732e696f2f62616467652f4d616e757363726970742d4e6575726f7068737963686f706861726d61636f6c6f67792d626c7565)](https://www.nature.com/articles/s41386-018-0303-6)
[![Help](https://camo.githubusercontent.com/4c09aea8c46ebc86eb9b983e486c4eacc8b6f26bfc17817649866637d5a1cb23/68747470733a2f2f696d672e736869656c64732e696f2f62616467652f48656c702d57696b692d626c756576696f6c6574)](https://github.com/DrCoffey/DeepSqueak/wiki)
[![Gitter](https://camo.githubusercontent.com/7ea0d04373e952b29d9841a23fa301d007f66b57f9de6ba1233ac6bf885834eb/68747470733a2f2f696d672e736869656c64732e696f2f62616467652f436f6d6d756e6974792d4769747465722d666636396234)](https://gitter.im/DeepSqueak_Community/General)
[![Video](https://camo.githubusercontent.com/4ac50159fa0bc12c7c6d7e0018981021cb8e203924964122c3327faf58c7a908/68747470733a2f2f696d672e736869656c64732e696f2f62616467652f596f75547562652d5665726765253230536369656e63652d726564)](https://youtu.be/25LYVxTUZhM)
[![Twitter
Follow](https://camo.githubusercontent.com/51e14ceb3b49e0fb9965a09148568d11ec4ba54f540d3b603081b120cc198d20/68747470733a2f2f696d672e736869656c64732e696f2f747769747465722f666f6c6c6f772f4465657053717565616b5f5553563f7374796c653d736f6369616c)](https://twitter.com/DeepSqueak_USV)
[![View DeepSqueak on File Exchange](https://www.mathworks.com/matlabcentral/images/matlab-file-exchange.svg)](https://www.mathworks.com/matlabcentral/fileexchange/71421-deepsqueak)

[![gify](https://camo.githubusercontent.com/7322294a80eb3f24f51ea131719e4ecaf99bce3915d1ab70bfe605380cc121ee/68747470733a2f2f6d656469612e67697068792e636f6d2f6d656469612f5a5a4858504f3667563946586c42396a566c2f67697068792e676966)](https://camo.githubusercontent.com/7322294a80eb3f24f51ea131719e4ecaf99bce3915d1ab70bfe605380cc121ee/68747470733a2f2f6d656469612e67697068792e636f6d2f6d656469612f5a5a4858504f3667563946586c42396a566c2f67697068792e676966)

**V3 Major Upgrades**

-   Brand New YOLO V2 based Detection Architechture
-   Navigate Entire Audio Files to Quickly & Easily Refine Detections or
    Add New Boxes
-   Retrain Existing Networks With Your Own Recordings
-   Start From Scratch: Hand Box Calls and Train a New Species Detector
-   Contour Invarient Clustering With Variational Auto Encoders
-   Brand New Clustering GUI

**Importing calls from MUPET, Sonic Visualizer or Raven**

1.  Choose the log file, then the audio file it was made from.
2.  Choose a name and folder in "Save Call File". Example: `log.csv` with `rec.wav` saved as `log.mat` in your detection folder.
3.  The new file appears in the detection file list. If you saved it somewhere else, select that folder as the detection folder.

Cancel in any of the three dialogs stops the import and writes nothing; start the import again to retry.

## Try the bundled example

1. Open the repository folder in MATLAB R2020b or later and run `DeepSqueak`. Install the required toolboxes; see the upstream [documentation](https://github.com/DrCoffey/DeepSqueak/wiki).
2. The default `Audio/` and `Detections/` folders contain matching mouse and rat examples. If you have changed the folder settings, select those folders again from the File menu.
3. Choose an example in **Detected Call Files** and press **Load Calls**. If prompted to locate its audio, choose the matching species recording in `Audio/`.
4. Select a call. Use Play (or **P**) to listen. The default playback rate of 0.05 slows ultrasonic calls down; playback does not modify the recording. Use **E** and **Q** to navigate calls and **A** / **R** to accept or reject them. If you browse to a focus window without the selected call, playback and keyboard edits (including labels and Delete) are blocked until you click a visible call or navigate to one. To practise editing or saving, copy the example detection file to a separate working folder first.

Copyright © 2021 by Ruby Marx, Kevin Coffey, Robert Ciszek, & Leonardo Lara-Valderrábano All Rights Reserved.
