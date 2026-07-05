/+
    bitrot - silent data corruption detector for personal backups
    -----------------------------------------------------------------
    ZFS/Btrfs catch bit rot via built-in checksumming. almost nobody's
    external HDD, SD card, or plain ext4/NTFS backup drive has that.
    this does the same job at the application level: remember every
    file's hash, size, and mtime; on a later run, if size+mtime are
    UNCHANGED but the hash differs, the file corrupted silently on
    disk with no legitimate write ever happening - that's bit rot
 
    important: store the state file on a DIFFERENT drive than the one
    you're scanning. if the state file lives on the same failing
    drive, corruption could damage your trust anchor right along with
    the data it's supposed to protect.

    see `printUsage()` or run with --help for usage.
+/

import files;
import json;

import std.file;import std.path : buildPath;
import std.json;
import std.getopt;
import std.exception : enforce;
import std.algorithm : sort;
import std.path;
import std.string : toLower;
import std.stdio;


enum Arg { BASELINE, CHECK, USER_IS_DUMBASS }

struct Args {
    Arg what;
    string dir;
    string statePath;
    bool printUnchanged;
    bool printMissing;
    bool printModified;
    bool printAdded;
    bool doUpdate;
}

int doBaseline(string dir, Args args) {
    writeln("scanning " ~ dir ~ " ...");
    auto entries = scanDirectory(dir);
    saveState(entries, args.statePath);
    writeln("baseline saved: ", entries.length, " files -> ", args.statePath);
    return 0;  // proper error handling will be added in the future, probably
}

int doCheck(string dir, Args args) {
    auto baseline = loadState(args.statePath);
    writeln("scanning " ~ dir ~ " ...");
    auto current = scanDirectory(dir);

    string[] corrupted, missing, modified, added, unchanged;

    foreach (path, base; baseline) {
        auto currPtr = path in current;
        if (currPtr is null) {
            missing ~= path;
            continue;
        }

        auto curr = *currPtr;
        if (curr.size == base.size && curr.mtime == base.mtime) {
            if (curr.hash != base.hash) {
                corrupted ~= path;
            } else {
                unchanged ~= path;
            }
        } else {
            modified ~= path;
        }
    }

    foreach(path, curr; current) {
        if ((path in baseline) is null) {
            added ~= path;
        }
    }

    sort(corrupted);
    sort(missing);
    sort(modified);
    sort(added);
    sort(unchanged);

    writeln();

    if (corrupted.length) {
        writeln("!! BITROT DETECTED (", corrupted.length, ")");
        foreach (p; corrupted) writeln(p);
        writeln("   unchanged size & mtime, but different content.");
        writeln("   restore these from a previous backup if you have one.");
    } else {
        writeln("no bitrot detected");
    }

    if (missing.length && args.printMissing) {
        writeln("missing (", missing.length, "):");
        foreach(p; missing) writeln(p);
    }

    if (modified.length && args.printModified) {
        writeln("modified (", modified.length, "):");
        foreach(p; modified) writeln(p);
    }

    if (added.length && args.printAdded) {
        writeln("added (", added.length, "):");
        foreach(p; added) writeln(p);
    }

    if (args.printUnchanged) {
        writeln("unchanged: ", unchanged.length, " files");
    }

    if (args.doUpdate) {
        // adopt legitimate modifications and new files into the baseline.
        // deliberately do NOT adopt corrupted files' new hashes - they
        // stay flagged until you consciously re-baseline after fixing them.
        auto updated = baseline.dup;
        foreach (p; missing) updated.remove(p);
        foreach (p; modified) updated[p] = current[p];
        foreach (p; added) updated[p] = current[p];
        saveState(updated, args.statePath);
        writeln("\nbaseline updated (corrupted entries left as-is so they keep alerting).");
    }

    return corrupted.length > 0 ? 1 : 0;
}

void printUsage() {
    writeln("bitrot - silent data corruption detector\n");
    writeln("  bitrot baseline <dir> (--statePath state.json | -s state.json)");
    writeln("  bitrot check    <dir> (--statePath state.json | -s state.json ) (--update | -u) 
               (--printUnchanged | -c) (--printMissing | -m) (--printModified | -d) (--printAdded | -a)"
    );
}

int main(string[] argsStrArr) {
	if (argsStrArr.length < 3) {
        printUsage();
        return 1;
    }

    Args args;
    args.what = argsStrArr[1].toLower() == "baseline" 
                        ? Arg.BASELINE : argsStrArr[1].toLower == "check" 
                            ? Arg.CHECK : Arg.USER_IS_DUMBASS;

    auto dir = argsStrArr[2];
    auto rest = argsStrArr[0] ~ argsStrArr[3..$];

    args.statePath = buildPath(dir, ".bitrotstate.json");

    auto opts = getopt(rest,
        "s", "path to the state file (default=<dir>/.bitrotstate.json)", &args.statePath,
        "statePath", "path to the state file (default=<dir>/.bitrotstate.json)", &args.statePath,
        "u", "adopt legitimate changes/new files into the baseline", &args.doUpdate,
        "update", "adopt legitimate changes/new files into the baseline", &args.doUpdate,
        "c", "print unchanged files (just the amount) when using `check`", &args.printUnchanged,
        "printUnchanged", "print unchanged files (just the amount) when using `check`", &args.printUnchanged,
        "m", "print missing files (list) when using `check`", &args.printMissing,
        "printMissing", "print missing files (list) when using `check`", &args.printMissing,
        "d", "print modified files (list) when using `check`", &args.printModified,
        "printModified", "print modified files (list) when using `check`", &args.printModified,
        "a", "print added files (list) when using `check`", &args.printAdded
    );

    if (opts.helpWanted) {
        defaultGetoptPrinter(argsStrArr[0], opts.options);
        return 0;
    }

    enforce (exists(dir) && isDir(dir), "not a directory: " ~ dir);

    final switch (args.what) {
        case Arg.BASELINE:
            return doBaseline(dir, args);
        case Arg.CHECK:
            return doCheck(dir, args);
        case Arg.USER_IS_DUMBASS:
            printUsage();
            return 1;
    }
}
