#include "InitFLEX.h"

static id (*FLXGetManager)(void);
static SEL (*FLXRevealSEL)(void);
static Class (*FLXWindowClass)(void);

static BOOL initialized = NO;
static id flexManager = nil;
static SEL flexShowSEL = nil;
static NSHashTable *windowsWithGestures = nil;

@implementation InitFLEX

+ (void *)loadLibFLEX {
  NSString *exec = NSProcessInfo.processInfo.arguments.firstObject;
  NSString *bundledPath = [[exec.stringByDeletingLastPathComponent
      stringByAppendingPathComponent:@"Frameworks"]
      stringByAppendingPathComponent:@"libFLEX.dylib"];
  if ([NSFileManager.defaultManager fileExistsAtPath:bundledPath]) {
    return dlopen(bundledPath.UTF8String, RTLD_LAZY);
  }
  return NULL;
}

+ (void)init {
  void *handle = [self loadLibFLEX];
  if (!handle)
    return;

  void *symHandle = handle ?: RTLD_DEFAULT;
  FLXGetManager = (id (*)(void))dlsym(symHandle, "FLXGetManager");
  FLXRevealSEL = (SEL (*)(void))dlsym(symHandle, "FLXRevealSEL");
  FLXWindowClass = (Class (*)(void))dlsym(symHandle, "FLXWindowClass");

  if (!FLXGetManager || !FLXRevealSEL) {
    NSLog(@"KakaoTweaks: failed to resolve libFLEX entry points");
    return;
  }

  flexManager = FLXGetManager();
  flexShowSEL = FLXRevealSEL();
  windowsWithGestures = [NSHashTable weakObjectsHashTable];
  initialized = YES;

  NSLog(@"KakaoTweaks: FLEX injected");
}

+ (void)attachFingerGesture:(UIWindow *)window {
  if (!initialized)
    return;

  Class flexWindow = [NSClassFromString(@"FLEXWindow") class];
  BOOL isFLEXWindow = [window isKindOfClass:flexWindow];
  if (isFLEXWindow || [windowsWithGestures containsObject:window])
    return;

  [windowsWithGestures addObject:window];
  UILongPressGestureRecognizer *gesture =
      [[UILongPressGestureRecognizer alloc] initWithTarget:flexManager
                                                    action:flexShowSEL];
  gesture.minimumPressDuration = 0.5;
  gesture.numberOfTouchesRequired = 3;
  [window addGestureRecognizer:gesture];
}

@end