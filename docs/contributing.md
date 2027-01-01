# Contributing

TMF lives on [GitHub](https://github.com/TMF3/TMF). Pull requests go to the `dev` branch.

## Build and check

TMF is built with [HEMTT](https://hemtt.dev). Before opening a pull request, run the same check as CI:

```
hemtt check --error-on-all
```

Every pull request gets a signed build, which you can download from the artifacts of its CI run.

## Test

The [test mission](https://github.com/TMF3/TMF/blob/dev/tmf_test.Stratis/README.md) checks modules and waves on a local dedicated server, and has steps for testing the rest by hand.

## Release

1. Update `MAJOR`, `MINOR` or `PATCH` in `addons/main/script_mod.hpp` and merge it. `BUILD` is set to the build date automatically.
2. Push a tag with the same version, for example `v2.0.0`.
3. Review and publish the draft release that CI creates. This also updates the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=2049316130) item.

## Edit these docs

The docs are Markdown files in the [`docs`](https://github.com/TMF3/TMF/tree/dev/docs) folder, built with [Zensical](https://zensical.org). Every page has an edit button that opens the file on GitHub.

To preview the site locally:

```
pip install -r requirements-docs.txt
zensical serve
```

Then open <http://localhost:8000/TMF/>. Changes to `docs` merged into `dev` are published automatically.
