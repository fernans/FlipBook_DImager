# FlipBook_DImager

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

Four ActionScript 3 / Adobe AIR prototypes of an interactive photo flipbook for Windows kiosks. The `Simple` variants flip through JPG/FLV pages with mouse gestures; the `Megazine` variants render the book with the MegaZine3 component. Two variants read a Panasonic D-Imager depth camera through the Omek/D-Imager native extensions, and two read a Microsoft Kinect through the AS3NUI AirKinect ANE. Each variant ships its AS3 sources, FLA/SWF files, runtime configuration, sample media, native DLLs/ANE/SWC dependencies and a packaged Adobe AIR application.

For security reasons, some parts of the project may have been edited or removed. The folders `refs/DImager-TextosCabeza/`, `refs/FotosHaz/` and `refs/FotosHaz_Channel_FlipBook/` are copies of other projects in the same batch and are excluded from publication, together with the keygen `refs/DImager-TextosCabeza/Registro_KeyGen.exe`. They remain on disk but are ignored by Git. Third-party libraries and their headers/licenses are preserved (for example `FlipBook_Simple_Kinect/refs/Air-Kinect-Gesture-Lib-master/`, the Adobe AIR WebKit LGPL notices and the FlashSandy `DistortImage.as` copyright header). No source code was modified. Every individual file is below 100 MB, so no large-file Release is required.

## Requirements / How to run

- ActionScript 3 sources and Adobe Flash Professional (or a compatible FLA publisher) to edit the authoring files (`FotosHaz.fla`, `video.fla`, etc.).
- Adobe AIR 3.x runtime (Windows x86). Packaged apps are included under `dev/*.app/` together with their installers/EXEs; the AIR 1.0 runtime is bundled inside those folders.
- D-Imager variants (`flipBook_Megazine_DImager`, `flipBook_Simple_DImager`): Panasonic D-Imager / Omek runtime (`BodyMotion.dll`, `cv100.dll`, `cxcore100.dll`, `highgui100.dll`, `Dimagerdll.dll`, `FBXReader.dll`, `Shadow.dll`, `Vision.dll`) and `ObekPlugin.ane`. Gesture models are in `dev/Classifiers/`. The camera recording fallback uses `dev/camrec/` and `*.pan` files.
- Kinect variants (`flipBook_Megazine_Kinect`, `FlipBook_Simple_Kinect`): Microsoft Kinect with `airkinect-2-core-mssdk.ane` and the AS3NUI/Tony Beltramelli gesture classes (`com/tonybeltramelli/`). Third-party sources are also kept in `FlipBook_Simple_Kinect/refs/`.
- `Megazine` variants additionally need `megazine3.swc` and a `.mz3` book definition; `Simple` variants use `greensock.swc` for tweens.
- Runtime behaviour is configured in `<variant>/dev/config.xml` (reset timeout and ordered list of media). Example media lives in `<variant>/dev/media/` (`01.jpg`–`19.jpg`, `video.flv`, `video.swf`).
- To run an existing build on Windows, install Adobe AIR and launch the corresponding EXE inside the packaged `.app` folder. To rebuild, open the FLA from `dev/`, point the AIR application descriptor (`FotosHaz-app.xml` or `MegazineKinect-app.xml`) at the desired runtime and publish with Flash. No automated build script is included.

## Disclaimer

The software is provided "as is", without warranty of any kind. No liability is accepted for any errors or damages resulting from its use.

> **AI training**: the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

---

# FlipBook_DImager

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

Cuatro prototipos en ActionScript 3 / Adobe AIR de un libro de fotos interactivo para quioscos de Windows. Las variantes `Simple` pasan páginas JPG/FLV mediante gestos del ratón; las variantes `Megazine` renderizan el libro con el componente MegaZine3. Dos variantes leen una cámara de profundidad Panasonic D-Imager a través de las extensiones nativas de Omek/D-Imager, y dos leen un Microsoft Kinect mediante la ANE AirKinect de AS3NUI. Cada variante incluye las fuentes AS3, los archivos FLA/SWF, la configuración de ejecución, multimedia de ejemplo, DLLs/ANE/SWC nativos y una aplicación Adobe AIR empaquetada.

Por motivos de seguridad, es posible que algunas partes se encuentren editadas o eliminadas. Las carpetas `refs/DImager-TextosCabeza/`, `refs/FotosHaz/` y `refs/FotosHaz_Channel_FlipBook/` son copias de otros proyectos del mismo lote y quedan excluidas de la publicación, junto con el keygen `refs/DImager-TextosCabeza/Registro_KeyGen.exe`. Permanecen en disco pero Git las ignora. Se conservan las librerías de terceros y sus cabeceras/licencias (por ejemplo `FlipBook_Simple_Kinect/refs/Air-Kinect-Gesture-Lib-master/`, los avisos LGPL de WebKit de Adobe AIR y la cabecera de copyright de `DistortImage.as` de FlashSandy). No se modificó código fuente. Todos los archivos individuales tienen menos de 100 MB, por lo que no se requiere ningún Release de archivos grandes.

## Requisitos / Cómo ejecutar

- Fuentes ActionScript 3 y Adobe Flash Professional (o un publicador FLA compatible) para editar los archivos de autoría (`FotosHaz.fla`, `video.fla`, etc.).
- Runtime de Adobe AIR 3.x (Windows x86). Las apps empaquetadas están en `dev/*.app/` junto con sus instaladores/EXE; el runtime AIR 1.0 está incluido dentro de esas carpetas.
- Variantes D-Imager (`flipBook_Megazine_DImager`, `flipBook_Simple_DImager`): runtime Panasonic D-Imager / Omek (`BodyMotion.dll`, `cv100.dll`, `cxcore100.dll`, `highgui100.dll`, `Dimagerdll.dll`, `FBXReader.dll`, `Shadow.dll`, `Vision.dll`) y `ObekPlugin.ane`. Los modelos de gestos están en `dev/Classifiers/`. El modo de respaldo con grabación de cámara usa `dev/camrec/` y archivos `*.pan`.
- Variantes Kinect (`flipBook_Megazine_Kinect`, `FlipBook_Simple_Kinect`): Microsoft Kinect con `airkinect-2-core-mssdk.ane` y las clases de gestos de AS3NUI/Tony Beltramelli (`com/tonybeltramelli/`). Las fuentes de terceros también se conservan en `FlipBook_Simple_Kinect/refs/`.
- Las variantes `Megazine` necesitan además `megazine3.swc` y un libro `.mz3`; las variantes `Simple` usan `greensock.swc` para las interpolaciones.
- El comportamiento en ejecución se configura en `<variant>/dev/config.xml` (tiempo de reinicio y lista ordenada de multimedia). La multimedia de ejemplo está en `<variant>/dev/media/` (`01.jpg`–`19.jpg`, `video.flv`, `video.swf`).
- Para ejecutar una compilación existente en Windows, instala Adobe AIR y lanza el EXE correspondiente dentro de la carpeta `.app` empaquetada. Para recompilar, abre el FLA de `dev/`, apunta el descriptor de aplicación AIR (`FotosHaz-app.xml` o `MegazineKinect-app.xml`) al runtime deseado y publica con Flash. No se incluye ningún script de compilación automática.

## Aviso

El software se proporciona «tal cual», sin ningún tipo de garantía. No se acepta responsabilidad alguna por los errores o daños que puedan producir como consecuencia de su uso.

> **Entrenamiento de IA**: no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).
