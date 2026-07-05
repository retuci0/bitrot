# bitrot detector

> simple bitrot (silent data corruption) detector written in D.


## why D?

because it's what's C++ was supposed to be.


## usage

### building

> make sure to have LDC2 or DMD installed (D compilers)

1. `dub build`
2. `./build/bitrot <args>`

### args

`bitrot baseline <dir> (--statePath state.json | -s state.json)`
or
`bitrot check    <dir> (--statePath state.json | -s state.json ) (--update | -u) (--printUnchanged | -c) (--printMissing | -m) (--printModified | -d) (--printAdded | -a)`

```
check:              run in check mode (checks for bitrot)
baseline            run in baseline mode (keeps tracks of files)
<dir>               directory to check/baseline

-s                  path to the state file (default=<dir>/.bitrotstate.json)
        --statePath path to the state file (default=<dir>/.bitrotstate.json)
-u                  adopt legitimate changes/new files into the baseline
           --update adopt legitimate changes/new files into the baseline
-c                  print unchanged files (just the amount) when using `check`
   --printUnchanged print unchanged files (just the amount) when using `check`
-m                  print missing files (list) when using `check`
     --printMissing print missing files (list) when using `check`
-d                  print modified files (list) when using `check`
    --printModified print modified files (list) when using `check`
-a                  print added files (list) when using `check`
-h                  shows help
             --help shows help
```


## license

[MIT](LICENSE)


## contributions

yes please.