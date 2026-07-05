module args;


enum Arg { BASELINE, CHECK, USER_IS_DUMBASS }

struct Args {
    Arg what;
    string dir;
    string statePath;
    string[] ignorePaths;
    bool verbose;
    bool printUnchanged;
    bool printMissing;
    bool printModified;
    bool printAdded;
    bool doUpdate;
}
