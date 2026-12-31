# Third-party resources

The MIT license covers the original source and documentation in this repository. Dependencies are installed separately. Inspect each distribution's license files for bundled components before redistributing a packaged application.

| Component | Scope |
| --- | --- |
| [MediaPipe](https://github.com/google-ai-edge/mediapipe) | Apache-2.0 library. The separate [Pose Landmarker Heavy model](https://developers.google.com/edge/mediapipe/solutions/vision/pose_landmarker) is fetched at initialization and checked against model.sha256. We do not distribute or relicense its weights. |
| [OpenCV Python](https://github.com/opencv/opencv-python) | OpenCV and contrib modules, Python packaging and bundled libraries have separate notices. The pinned wheel reports Apache-2.0. |
| [imageio-ffmpeg](https://github.com/imageio/imageio-ffmpeg) | BSD-2-Clause Python wrapper. [FFmpeg](https://ffmpeg.org/legal.html) binaries and codecs have their own terms. The renderer requires libx264. |
| [NumPy](https://github.com/numpy/numpy), [SciPy](https://github.com/scipy/scipy), [Pillow](https://github.com/python-pillow/Pillow) | BSD-family scientific libraries and MIT-CMU imaging library, with additional component notices in the wheels. |
| Fonts, Node.js, curl and Wrangler | External tools or system assets. No copies are included. |
| CSIA guides and third-party demonstration videos | External links only. Authors retain their rights. No affiliation or endorsement is implied. |

See [the pinned environment](06_Analysis_Engine/requirements.txt) for the complete Python dependency list. The repository includes no skier footage, third-party training datasets or prebuilt model binaries.

## Optional pose experiment


No third-party inference adapter or reference skiing clip is distributed. The synthetic example is generated locally by this project.

## Browser preview

Web dependencies are pinned in [the npm lockfile](web/package-lock.json). The optional build writes licenses into the static site and the standalone HTML. The source archive carries no model, compiled runtime, example recording, user record or external research dataset.

| Component | Browser distribution |
| --- | --- |
| [ONNX Runtime Web](https://github.com/microsoft/onnxruntime) | Version 1.31.1 and its WebAssembly runtime. MIT. |
| [RTMPose-m and RTMDet-nano](https://github.com/open-mmlab/mmpose/tree/main/projects/rtmpose) | Pose and person-detector weights published by the OpenMMLab MMPose project under Apache-2.0. The build verifies the fixed archives from `download.openmmlab.com`, extracts the ONNX files and stores their weights as half floats. Their training sets are listed on the project page. |
| [Mediabunny](https://registry.npmjs.org/mediabunny/-/mediabunny-1.66.8.tgz) | Version 1.66.8 under MPL-2.0. The link supplies the upstream source used by the bundle. |
| [esbuild](https://esbuild.github.io/) and [axe-core](https://github.com/dequelabs/axe-core) | Development and test tooling. Neither is loaded as an external service by the web app. |
