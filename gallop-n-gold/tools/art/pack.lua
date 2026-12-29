-- Aseprite CLI script: builds .aseprite sources (layers + tags) from baked strips and exports sheet + JSON.
-- aseprite -b --script-param job=<json> --script pack.lua
local f = io.open(app.params.job, "r"); local jobs = json.decode(f:read("a")); f:close()
for _, j in ipairs(jobs) do
  local spr = Sprite(j.w, j.h, ColorMode.RGB)
  spr:setPalette(Palette(2))
  local n = 0
  for _, c in ipairs(j.clips) do n = n + c[2] end
  for i = 2, n do spr:newEmptyFrame() end
  local first = spr.layers[1]
  for _, l in ipairs(j.layers) do
    local layer = spr:newLayer(); layer.name = l.name
    local strip = Image{ fromFile = l.file }
    for i = 1, n do
      local img = Image(j.w, j.h, ColorMode.RGB)
      img:drawImage(strip, Point(-(i - 1) * j.w, 0), 255, BlendMode.SRC)
      if not img:isEmpty() then spr:newCel(layer, i, img, Point(0, 0)) end
    end
  end
  spr:deleteLayer(first)
  local a = 1
  for _, c in ipairs(j.clips) do
    local t = spr:newTag(a, a + c[2] - 1); t.name = c[1]
    for i = a, a + c[2] - 1 do spr.frames[i].duration = (c[3] or 83) / 1000 end
    a = a + c[2]
  end
  spr:saveAs(j.out)
  for _, l in ipairs(spr.layers) do
    for _, m in ipairs(spr.layers) do m.isVisible = (m == l) end
    app.command.ExportSpriteSheet{ ui = false, askOverwrite = false, type = SpriteSheetType.ROWS, columns = j.cols,
      textureFilename = j.sheet .. "_" .. l.name .. ".png", dataFilename = j.data, dataFormat = SpriteSheetDataFormat.JSON_ARRAY,
      listTags = true, listLayers = false, listSlices = false, mergeDuplicates = false, trim = false }
  end
  spr:close()
  print("ok " .. j.out)
end
