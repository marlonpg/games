# Art guide

- **Method.** Horses, buildings, props and people are modelled as distance fields in Python and rendered straight to pixel art at final size. Aseprite files keep the layers and tags. Nothing is traced from an image.
- **Light.** Upper left and toward the viewer. Shadows lean right and are a separate layer.
- **Colour.** Six-step ramps: shadows turn cool and saturated, highlights warm. Horse sheets store material and shade, and a shader applies coat, markings, tack and silks. One sheet per breed covers every coat.
- **Scale.** Race 37 px per metre. Ranch 22.627 px per metre, tile 64x32.
- **Canvas.** Race 160x112, foot origin 76,101. Ranch 96x90, origin 48,64. Portrait 272x224, origin 124,202.
- **Names.** `<breed>_<race|ranch|portrait>_<body|tack|rider>`, `<building>_r<0|1>_<body|shadow|emission>`, `i_<icon>`, `bg_<layer>`, `c_<course item>`.
- **Interface.** Dark plum leather, brass corners, one gold action per view. Jersey 15 for text, Pixelify Sans for the logo only, because its 5 reads as an S.
- **Check at 1x and 3x** with nearest-neighbour scaling, and on the real background.
