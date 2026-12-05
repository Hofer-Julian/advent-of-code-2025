Run the tasks with:

```
pixi run py DAY PART
```
or

```
pixi run nu DAY PART
```

## Roc

The `.roc` solutions need [Roc 0.1.0](https://github.com/roc-lang/roc/releases/tag/0.1.0) on your `PATH`.
Run them from the repository root:

```
roc day-01/part-01.roc
```

and check them against the examples with:

```
roc test day-01/part-01.roc
```

Some solutions use the vendored [`roc-ascii`](vendor/roc-ascii) package.
