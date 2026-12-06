# LumaGlass

为 Quantumult X 制作清晰、成套的 PNG 图标。

## 当前图标

- [彩色：中国国旗](icons/Color/China.png)
- [黑白：中国国旗](icons/BlackWhite/China.png)

常用节点地区已各自生成彩色和黑白 PNG：香港、台湾、日本、新加坡、韩国、美国、英国、德国、法国、荷兰、加拿大、澳大利亚。

- [彩色总览](previews/Color.png)
- [黑白总览](previews/BlackWhite.png)

所有图标均为 1024 × 1024 PNG，旗面保持相应国旗比例。中国国旗五星的位置、朝向和尺寸按[国旗制法说明](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_5e1206b52a484dfdba6ea8b76d75a7f0.html)校准。白色画布和圆角旗面沿用图标集的简洁呈现。

彩色版保留旗帜的鲜明颜色，并加左上方柔和白光和细窄边缘高光；黑白版使用同一图案的灰度处理。

## 风格规则

- 以 Qure 的 `Color` 与 `Dark` 图标组、荷兰旗 PNG 为版式参考：主体简洁、轮廓明确、小尺寸仍容易辨认。
- 玻璃质感通过轻微反光表达，不使用玻璃球、厚重阴影、装饰性背景或多余光效。
- 每个图标分别输出到 `icons/Color/` 与 `icons/BlackWhite/`，文件统一使用 PNG。

## 重新生成

运行 `scripts/render_all.ps1` 可重新导出全部图标和总览图。也可分别运行 `scripts/render_china.ps1`、`scripts/render_common_regions.ps1` 和 `scripts/make_contact_sheets.ps1`。
