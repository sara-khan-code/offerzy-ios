// Never called: it only proves the SDK's names work from Objective-C.
@import Offerzy;
@import UIKit;

@interface OFZObjCDelegate : NSObject <OfferzyDelegate>
@end

@implementation OFZObjCDelegate
- (void)offerzyDidOpen {}
- (void)offerzyDidClose {}
- (void)offerzyDidReward:(OfferzyReward *)reward { NSLog(@"%f %@ %@", reward.amount, reward.currency, reward.offerName); }
- (void)offerzyDidFail:(OfferzyError *)error { NSLog(@"%@ %@ %d %ld", error.codeName, error.message, error.isRetryable, (long)error.code); }
@end

static void OFZObjCUse(UIViewController *controller, OFZObjCDelegate *delegate) {
    [Offerzy configureWithPlacementKey:@"YOUR_PUBLIC_KEY"];
    [Offerzy setUser:@"user-1"];
    Offerzy.delegate = delegate;
    BOOL opened = [Offerzy openWithPlacementKey:@"YOUR_PUBLIC_KEY" userId:@"user-1"];
    opened = [Offerzy openWithPlacementKey:@"YOUR_PUBLIC_KEY" userId:@"user-1" from:controller];
    opened = [Offerzy openWithPlacementKey:@"YOUR_PUBLIC_KEY" userId:@"user-1" from:nil options:[[OfferzyShowOptions alloc] init]];
    opened = [Offerzy show];
    opened = [Offerzy showFrom:controller];
    opened = [Offerzy showFrom:controller options:[[OfferzyShowOptions alloc] initWithOfferId:nil sub1:@"home" sub2:nil sub3:nil sub4:nil sub5:nil]];
    opened = [Offerzy showFrom:nil options:[[OfferzyShowOptions alloc] init]];
    [Offerzy setLogLevel:OfferzyLogLevelDebug];
    [Offerzy close];
    NSLog(@"%@ %d %d", Offerzy.sdkVersion, Offerzy.isShowing, opened);
    [Offerzy setUser:nil];
    if (OfferzyErrorCodeLoadFailed == 5) NSLog(@"codes");
}

__attribute__((used)) static void (*OFZKeep)(UIViewController *, OFZObjCDelegate *) = OFZObjCUse;
