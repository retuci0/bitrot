module files;

import std.file;
import std.stdio : File;
import std.digest.sha : SHA256, toHexString;


struct Entry {
	string path;
	ulong size;
	long mtime;
	string hash;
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

Entry[string] scanDirectory(string dir) {
    Entry[string] result;
    foreach (DirEntry de; dirEntries(dir, SpanMode.breadth)) {
        if (!de.isFile) continue;
        Entry e;
        e.path = de.name;
        e.size = de.size;
        e.mtime = de.timeLastModified.toUnixTime();
        e.hash = hashFile(de.name);
        result[e.path] = e;
    }
    return result;
}

