//
//  ZegoExpressEngine+CustomAudioSource.h
//  ZegoExpressEngine
//
//  Copyright © 2019 Zego. All rights reserved.
//

#import "ZegoExpressDefines.h"
#import "ZegoExpressEngine.h"

NS_ASSUME_NONNULL_BEGIN

@interface ZegoExpressEngine (CustomAudioSource)

/// Create custom audio source instance.
///
/// Available since: 3.25.0
/// Description: Create custom audio source instance.
/// Use cases: Typically used to create an independent custom audio source and mix it into the publish stream as a mix source.
/// When to call: After the engine is created [createEngine].
/// Restrictions: None.
/// Caution:
///  1. ZegoCustomAudioSource can only be used as a mix source, not as the main capture source.
///  2. Currently, up to 2 custom audio source instances are supported, with the screen sharing audio source occupying one instance.
///
/// @return Custom audio source instance.
- (ZegoCustomAudioSource *)createCustomAudioSource;

/// Destroy custom audio source instance.
///
/// Available since: 3.25.0
/// Description: Destroy custom audio source instance.
/// Use cases: Typically used to destroy a custom audio mix source instance.
/// When to call: After the engine is created [createEngine].
/// Restrictions: None.
/// Caution: ZegoCustomAudioSource can only be used as a mix source, not as the main capture source.
///
/// @param source Custom audio source instance.
- (void)destroyCustomAudioSource:(ZegoCustomAudioSource *)source;

@end

NS_ASSUME_NONNULL_END
