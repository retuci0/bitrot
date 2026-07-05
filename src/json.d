module json;

import files;

import std.conv;
import std.file;
import std.json;

import std.exception : enforce;


void saveState(Entry[string] entries, string statePath) {
    JSONValue[] arr;
    foreach (path, e; entries) {
        JSONValue obj;
        obj["path"] = e.path;
        obj["size"] = cast(long) e.size;
        obj["mtime"] = e.mtime;
        obj["hash"] = e.hash;
        arr ~= obj;
    }

    write(statePath, JSONValue(arr).toPrettyString());
}


Entry[string] loadState(string statePath) {
    enforce(exists(statePath), "state file not found: " ~ statePath ~ " (run `baseline` first)");
    auto json = parseJSON(cast(string) read(statePath));
    Entry[string] result;
    foreach (item; json.array) {
        Entry e;
        e.path  = item["path"].str;
        e.size  = item["size"].integer.to!ulong;
        e.mtime = item["mtime"].integer;
        e.hash  = item["hash"].str;
        result[e.path] = e;
    }
    return result;
}