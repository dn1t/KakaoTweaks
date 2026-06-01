#include <UIKit/UIKit.h>
#include <dlfcn.h>

@interface InitFLEX : NSObject

+ (void)init;
+ (void)attachFingerGesture:(UIWindow *)window;

@end
