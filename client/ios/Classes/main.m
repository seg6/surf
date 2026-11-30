#import <UIKit/UIKit.h>
#import "RBAppDelegate.h"

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([RBAppDelegate class]));
    }
}

#ifdef SURF_IOS5_STARTUP
#include <unistd.h>
__attribute__((noreturn)) void surf_start(void) {
    static char name[] = "SurfStartup";
    static char *argv[] = {name, NULL};
    static const char marker[] = "Surf iOS5: entered ARM entry point\n";
    write(STDERR_FILENO, marker, sizeof(marker) - 1);
    _exit(main(1, argv));
}
#endif
