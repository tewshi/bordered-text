## [3.1.1] - 2026-12-31
* update the screenshots to show the new example app
* add recipes for the caption, neon and sticker looks to the README, and describe the example app

## [3.1.0] - 2026-12-31
* add support for `Text.rich` children (previously threw a null check error)
* the stroke now follows `locale`, `textScaler`, `textWidthBasis` and `textHeightBehavior` of the child, so it no longer drifts from the text when these are set
* the stroke is hidden from screen readers, so the text is announced once instead of twice
* the stroke no longer takes part in text selection, so text inside a `SelectionArea` is copied once instead of twice
* text shadows are now cast by the stroke instead of being painted on top of it
* add `strokeMiterLimit` to control spikes on pointed glyphs when using `StrokeJoin.miter`
* `textAlignment` now accepts any `AlignmentGeometry`
* assert that `strokeWidth` is not negative
* add `debugFillProperties`, so the widget's properties show up in the widget inspector
* declare the minimum Flutter version (3.41.0) that matches the Dart SDK constraint
* add pub.dev topics, screenshots, repository and issue tracker links
* rewrite the README and API docs, and expand the example
* replace Travis CI with GitHub Actions

## [3.0.2] - 2026-04-13
* bump sdk version and upgrade dependencies

## [3.0.1] - 2025-11-17
* reformat files correctly

## [3.0.0] - 2025-11-17
* minor bug fixes
* bump version and flutter sdk to 3.x.x

## [2.0.0] - 2021-03-03
* add web support

## [1.0.1] - 2020-10-26
* upgrade android project to use v2 embedding
* upgrade gradle and kotlin versions for example
* raise compile sdk version and target sdk to API level 30

## [1.0.0] - 2020-01-23
* fixes text direction on widget root

## [0.1.4] - 2019-06-27
* fixes sdk constraint in example

## [0.1.3] - 2019-06-25
* fixes sdk constraint

## [0.1.2] - 2019-06-24
* updates version number

## [0.1.1] - 2019-06-24
* Adds sample image
* upgrades package dependencies

## [0.1.0] - 2019-06-14
* Adds example
* removes undefined textWidthBasis parameter
* updates package description

## [0.0.1] - 2019-06-13
* Initial release.
