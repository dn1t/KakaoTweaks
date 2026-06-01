#import "Tweak.h"

%hook UIWindow

- (void)becomeKeyWindow {
  %orig;
  [InitFLEX attachFingerGesture:self];
}

%end

%ctor {
  [InitFLEX init];
  NSLog(@"KakaoTweaks loaded");
}
