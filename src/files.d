module files;

import args;

import std.file;
import std.path;
import std.stdio : File, writeln;
import std.digest.sha : SHA256, toHexString;


struct Entry {
	string path;
	ulong size;
	long mtime;
	string hash;
}

bool isIgnored(string path, string[] ignorePaths) {
    import std.algorithm : canFind;
    import std.string : startsWith;
    string absPath = absolutePath(path);
    foreach (ip; ignorePaths) {
        string absIgnore = absolutePath(ip);
        if (absPath.startsWith(absIgnore) || absPath == absIgnore) {
            return true;
        }
    }
    return false;
}

string hashFile(string path) {
    SHA256 sha;
    sha.start();
    auto f = File(path, "rb");
    ubyte[65536] buffer;
    while (true) {
        auto chunk = f.rawRead(buffer[]);
        if (chunk.length == 0) break;
        sha.put(chunk);
    }
    return toHexString(sha.finish()).idup;
}

Entry[string] scanDirectory(string dir, Args args) {
    Entry[string] result;
    foreach (DirEntry de; dirEntries(dir, SpanMode.breadth)) {
        if (!de.isFile) continue;
        if (isIgnored(de.name, args.ignorePaths)) {
            if (args.verbose) writeln("ignored: " ~ de.name);
            continue;
        }
        if (args.verbose) writeln("current: " ~ de.name);
        Entry e;
        e.path = de.name;
        e.size = de.size;
        e.mtime = de.timeLastModified.toUnixTime();
        e.hash = hashFile(de.name);
        result[e.path] = e;
    }
    return result;
}
