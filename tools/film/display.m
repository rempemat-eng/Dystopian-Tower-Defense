// CI only. The stock Apple Silicon runner usually offers a 1024×768 desktop.
// Set a larger mode for this login session if available. Otherwise keep a
// temporary virtual SDR screen alive until the capture command exits.
#import <Cocoa/Cocoa.h>
#import <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <unistd.h>
@interface CGVirtualDisplayDescriptor : NSObject
@property (strong) NSString *name;
@property (strong) dispatch_queue_t queue;
@property uint32_t maxPixelsWide, maxPixelsHigh;
@property uint32_t serialNum, productID, vendorID;
@property CGSize sizeInMillimeters;
@property CGPoint redPrimary, greenPrimary, bluePrimary, whitePoint;
@end
@interface CGVirtualDisplayMode : NSObject
-(instancetype)initWithWidth:(unsigned int)w height:(unsigned int)h refreshRate:(double)hz;
@end
@interface CGVirtualDisplaySettings : NSObject
@property (strong) NSArray *modes;
@property unsigned int hiDPI;
@end
@interface CGVirtualDisplay : NSObject
@property (readonly) CGDirectDisplayID displayID;
-(instancetype)initWithDescriptor:(CGVirtualDisplayDescriptor *)desc;
-(BOOL)applySettings:(CGVirtualDisplaySettings *)settings;
@end

static int ready(CGDirectDisplayID d, const char *file) {
    const size_t w = CGDisplayPixelsWide(d), h = CGDisplayPixelsHigh(d);
    if (w < 1920 || h < 1130) return 0;
    NSArray *screens = NSScreen.screens;
    for (NSUInteger i = 0; i < screens.count; i++) {
        NSScreen *s = screens[i];
        if ([s.deviceDescription[@"NSScreenNumber"] unsignedIntValue] != d) continue;
        printf("::notice::Screen %lu id %u %zux%zu scale %.1f\n", (unsigned long)i,d,w,h,s.backingScaleFactor);
        fflush(stdout);
        FILE *f = fopen(file, "w");
        if (!f) return 0;
        fprintf(f, "%lu\n", (unsigned long)i);
        fclose(f);
        return 1;
    }
    return 0;
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        if (argc!=2 || !getenv("GITHUB_ACTIONS")) return 2;
        [NSApplication sharedApplication];
        const CGDirectDisplayID first = CGMainDisplayID();
        // Only applies while the disposable Actions worker is logged in.
        CFArrayRef modes = CGDisplayCopyAllDisplayModes(first,NULL);
        CGDisplayModeRef pick=NULL;
        for (CFIndex i=0;modes && i<CFArrayGetCount(modes);i++) {
            CGDisplayModeRef m = (CGDisplayModeRef)CFArrayGetValueAtIndex(modes,i);
            size_t w=CGDisplayModeGetWidth(m), h=CGDisplayModeGetHeight(m);
            if (w>=2048 && h>=1200 && (!pick || w<CGDisplayModeGetWidth(pick))) pick=m;
        }
        if (pick) CGDisplaySetDisplayMode(first,pick,NULL);
        if (modes) CFRelease(modes);
        if (ready(first,argv[1])) return 0;
        CGVirtualDisplayDescriptor *desc=[NSClassFromString(@"CGVirtualDisplayDescriptor") new];
        desc.name=@"Dustline film";
        desc.queue=dispatch_get_main_queue();
        desc.maxPixelsWide=2304; desc.maxPixelsHigh=1440;
        desc.vendorID=0x127; desc.productID=106; desc.serialNum=8426;
        desc.sizeInMillimeters=CGSizeMake(509,318);
        desc.redPrimary=CGPointMake(.640,.330);
        desc.greenPrimary=CGPointMake(.300,.600);
        desc.bluePrimary=CGPointMake(.150,.060);
        desc.whitePoint=CGPointMake(.3127,.3290);
        __attribute__((objc_precise_lifetime)) CGVirtualDisplay *display=[[NSClassFromString(@"CGVirtualDisplay") alloc] initWithDescriptor:desc];
        CGVirtualDisplaySettings *settings=[NSClassFromString(@"CGVirtualDisplaySettings") new];
        CGVirtualDisplayMode *mode=[[NSClassFromString(@"CGVirtualDisplayMode") alloc] initWithWidth:2304 height:1440 refreshRate:60.];
        if (!display || !mode || !settings) {
            fprintf(stderr, "::notice::Temporary screen unavailable.\n");
            return 3;
        }
        settings.hiDPI=0;
        settings.modes=@[mode];
        if (![display applySettings:settings]) return 4;
        for (int i=0;i<60;i++) {
            [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:.1]];
            if (ready(display.displayID,argv[1])) {
                [NSRunLoop.currentRunLoop run];
                return 0;
            }
        }
        fprintf(stderr, "::notice::No 1080p desktop.\n");
        return 5;
    }
}
