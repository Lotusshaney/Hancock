//
//  AppDelegate.m
//  CertAndSign
//
//  Created by Jeremy Agostino on 6/27/16.
//  Copyright © 2016 GroundControl. All rights reserved.
//

#import "AppDelegate.h"
#import "ViewController.h"
#import <Security/Security.h>

@interface MainWindowController : NSWindowController
@end

@implementation MainWindowController

- (void)windowDidLoad
{
	[super windowDidLoad];

	NSString *frameName = @"Hancock Main Window";
	if (![self.window setFrameUsingName:frameName]) {
		[self.window center];
	}
	[self.window setFrameAutosaveName:frameName];
	[self.window saveFrameUsingName:frameName];
}

@end

@interface AboutSkyView : NSView

@property (nonatomic) CGFloat drift;

@end

@implementation AboutSkyView

- (void)drawRect:(NSRect)dirtyRect
{
	NSColor *purple = [NSColor colorWithSRGBRed:0.19 green:0.13 blue:0.32 alpha:1];
	NSColor *midnight = [NSColor colorWithSRGBRed:0.035 green:0.06 blue:0.15 alpha:1];
	NSGradient *sky = [[NSGradient alloc] initWithStartingColor:midnight endingColor:purple];
	[sky drawInRect:self.bounds angle:35];

	CGFloat width = NSWidth(self.bounds);
	uint32_t seed = 2026;
	for (NSInteger index = 0; index < 150; index++) {
		seed = 1664525u * seed + 1013904223u;
		CGFloat x = (seed >> 16) / 65536.0;
		seed = 1664525u * seed + 1013904223u;
		CGFloat y = (seed >> 16) / 65536.0;
		CGFloat size = index % 13 == 0 ? 2.4 : 1;
		CGFloat position = fmod(x * width + self.drift * size, width);
		BOOL nearText = fabs(position - width / 2) < 125 && y > 0.16 && y < 0.85;
		[[NSColor colorWithWhite:1 alpha:(nearText ? 0.18 : 0.65)] setFill];
		NSRect star = NSMakeRect(position, y * NSHeight(self.bounds), size, size);
		[[NSBezierPath bezierPathWithOvalInRect:star] fill];
	}
}

@end

static void AddAboutLabel(NSView *view, NSString *text, CGFloat y, NSFont *font, NSColor *color)
{
	NSTextField *label = [NSTextField labelWithString:text];
	label.frame = NSMakeRect(20, y, NSWidth(view.bounds) - 40, font.pointSize + 8);
	label.alignment = NSTextAlignmentCenter;
	label.font = font;
	label.textColor = color;
	[view addSubview:label];
}

@interface AppDelegate () <NSWindowDelegate>

@property (nonatomic, strong) NSPanel *aboutPanel;
@property (nonatomic, strong) NSTimer *aboutTimer;

@end

@implementation AppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification
{
	// We may need to ask the user for permission to sign
	SecKeychainSetUserInteractionAllowed(true);
}

- (void)applicationWillTerminate:(NSNotification *)aNotification
{
	
}

- (IBAction)showAboutPanel:(id)sender
{
	if (!self.aboutPanel) {
		NSRect frame = NSMakeRect(0, 0, 460, 280);
		self.aboutPanel = [[NSPanel alloc] initWithContentRect:frame
			styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable
			backing:NSBackingStoreBuffered defer:NO];
		self.aboutPanel.title = @"About Hancock";
		self.aboutPanel.releasedWhenClosed = NO;
		self.aboutPanel.delegate = self;

		AboutSkyView *sky = [[AboutSkyView alloc] initWithFrame:frame];
		self.aboutPanel.contentView = sky;

		NSImageView *icon = [[NSImageView alloc] initWithFrame:NSMakeRect(190, 158, 80, 80)];
		icon.image = NSApp.applicationIconImage;
		icon.imageScaling = NSImageScaleProportionallyUpOrDown;
		[sky addSubview:icon];

		NSBundle *bundle = NSBundle.mainBundle;
		NSString *version = [bundle objectForInfoDictionaryKey:@"CFBundleShortVersionString"];
		NSString *build = [bundle objectForInfoDictionaryKey:@"CFBundleVersion"];
		NSString *credit = [bundle objectForInfoDictionaryKey:@"NSHumanReadableCopyright"];
		AddAboutLabel(sky, @"Hancock", 111, [NSFont boldSystemFontOfSize:30], NSColor.whiteColor);
		AddAboutLabel(sky, [NSString stringWithFormat:@"Version %@ (%@)", version, build],
			85, [NSFont systemFontOfSize:13], [NSColor colorWithWhite:1 alpha:0.82]);
		AddAboutLabel(sky, [credit stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet],
			43, [NSFont systemFontOfSize:13], NSColor.whiteColor);
		[self.aboutPanel center];
	}

	[self.aboutPanel makeKeyAndOrderFront:sender];
	if (!self.aboutTimer) {
		__weak AboutSkyView *sky = (AboutSkyView *)self.aboutPanel.contentView;
		self.aboutTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 / 30 repeats:YES block:^(NSTimer *timer) {
			if (NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion || !NSApp.isActive) {
				return;
			}
			sky.drift += 0.18;
			sky.needsDisplay = YES;
		}];
	}
}

- (void)windowWillClose:(NSNotification *)notification
{
	[self.aboutTimer invalidate];
	self.aboutTimer = nil;
}

/*
 * Convenience method to get the ViewController object that implements our app functionality
 */

- (ViewController *)mainViewController
{
	for (NSWindow * window in NSApp.orderedWindows) {
		id vc = window.contentViewController;
		if ([vc isKindOfClass:[ViewController class]]) {
			return vc;
		}
	}
	return nil;
}

/*
 * The openFile: and openFiles: methods are invoked when items are dragged onto our dock icon
 */

- (BOOL)application:(NSApplication *)sender openFile:(NSString *)filename
{
	return [[self mainViewController] handleDraggedFilename:filename];
}

- (void)application:(NSApplication *)sender openFiles:(NSArray<NSString *> *)filenames
{
	BOOL selected = filenames.count == 1 && [[self mainViewController] handleDraggedFilename:filenames.firstObject];
	[sender replyToOpenOrPrint:selected ? NSApplicationDelegateReplySuccess : NSApplicationDelegateReplyFailure];
}

@end
