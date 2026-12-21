//
//  ZegoExpressEngine+CustomMediaCrypto.h
//  ZegoExpressEngine
//
//  Copyright © 2019 Zego. All rights reserved.
//

#import "ZegoExpressDefines.h"
#import "ZegoExpressEngine.h"

NS_ASSUME_NONNULL_BEGIN

@interface ZegoExpressEngine (CustomMediaCrypto)

/// Sets the factory for custom media crypto.
///
/// Available since: 3.24.0
/// Description: Set the factory for custom media crypto while enabling the custom media crypto feature.
/// When to call: After [createEngine], while the engine is not yet started.
/// Caution: Once this feature is enabled for an engine instance, it is not recommended to disable it. Disabling requires stopping the engine before the operation can be invoked.
///
/// @param factory Custom media crypto factory
- (void)setCustomMediaCryptoFactory:(nullable id<ZegoCustomMediaCryptoFactory>)factory;

@end

NS_ASSUME_NONNULL_END
