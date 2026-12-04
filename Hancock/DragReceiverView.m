//
//  DragReceiverView.m
//  CertAndSign
//
//  Created by Jeremy Agostino on 6/27/16.
//  Copyright © 2016 GroundControl. All rights reserved.
//

#import "DragReceiverView.h"
#import "ViewController.h"
#import "AppDelegate.h"

@implementation DragReceiverView

- (void)drawRect:(NSRect)dirtyRect
{
	[super drawRect:dirtyRect];

	NSRect dropRect = NSMakeRect(24, 62, NSWidth(self.bounds) - 48, 146);
	NSBezierPath *outline = [NSBezierPath bezierPathWithRoundedRect:dropRect xRadius:11 yRadius:11];
	[NSColor.controlBackgroundColor setFill];
	[outline fill];
	[NSColor.separatorColor setStroke];
	CGFloat dash[] = {4, 3};
	[outline setLineDash:dash count:2 phase:0];
	[outline stroke];

	if (@available(macOS 11.0, *)) {
		NSImage *symbol = [NSImage imageWithSystemSymbolName:@"square.and.arrow.up" accessibilityDescription:nil];
		NSImageSymbolConfiguration *configuration = [NSImageSymbolConfiguration configurationWithPointSize:24 weight:NSFontWeightRegular];
		symbol = [symbol imageWithSymbolConfiguration:configuration];
		NSSize size = symbol.size;
		NSRect symbolRect = NSMakeRect(NSMidX(dropRect) - size.width / 2, 151, size.width, size.height);
		[symbol drawInRect:symbolRect];
	}
}

/*
 * These methods indicate that we support the given drag operation type
 */

- (NSDragOperation)draggingEntered:(id<NSDraggingInfo>)sender
{
	return [self allowedDraggingOperationForSender:sender];
}

- (NSDragOperation)draggingUpdated:(id<NSDraggingInfo>)sender
{
	return [self allowedDraggingOperationForSender:sender];
}

/*
 * This method receives the drag operation, with a file list
 */

- (BOOL)performDragOperation:(id<NSDraggingInfo>)sender
{
	if ([self allowedDraggingOperationForSender:sender] == NSDragOperationNone) {
		return NO;
	}
	
	NSArray<NSString *> *filenames = [sender.draggingPasteboard propertyListForType:NSFilenamesPboardType];
	ViewController *controller = [(AppDelegate *)NSApp.delegate mainViewController];
	return [controller handleDraggedFilename:filenames.firstObject];
}

/*
 * Explicitly support only "Filenames" to be dragged in, with "Copy" behavior
 */

- (NSDragOperation)allowedDraggingOperationForSender:(id<NSDraggingInfo>)sender
{
	NSArray<NSString *> *filenames = [sender.draggingPasteboard propertyListForType:NSFilenamesPboardType];
	NSString *extension = filenames.firstObject.pathExtension.lowercaseString;
	if (filenames.count == 1 && ([extension isEqualToString:@"pkg"] || [extension isEqualToString:@"mobileconfig"]) &&
		(sender.draggingSourceOperationMask & NSDragOperationCopy)) {
		return NSDragOperationCopy;
	}

	return NSDragOperationNone;
}

/*
 * Register for drag and drop support
 */

- (void)awakeFromNib
{
	[self registerForDraggedTypes:[NSArray arrayWithObject:NSFilenamesPboardType]];
}

@end
