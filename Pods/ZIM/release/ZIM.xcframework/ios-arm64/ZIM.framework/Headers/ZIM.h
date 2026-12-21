//
//
//  ZIM.h
//  ZIM
//
//  Copyright © 2021 Zego. All rights reserved.
//

#import "ZIMEventHandler.h"

NS_ASSUME_NONNULL_BEGIN

@interface ZIM : NSObject

/// Gets the SDK's version number.
///
/// Available since: 1.1.0.
/// Description: Get the SDK version.
/// Use cases:
/// 1. When the SDK is running, the developer finds that it does not match the expected situation and submits the problem and related logs to the ZEGO technical staff for locating. The ZEGO technical staff may need the information of the engine version to assist in locating the problem.
/// 2. Developers can also collect this information as the version information of the engine used by the app, so that the SDK corresponding to each version of the app on the line.
/// When to call: It can be called at any time.
+ (NSString *)getVersion
    // clang-format off
    NS_SWIFT_NAME(getVersion());
// clang-format on

/// Create a ZIM instance.
///
/// Available since: 2.3.0 and above.
/// Description: Create a ZIM instance for subsequent calls to other member functions.
/// When to call: Before calling other member functions, you must call this API to create a ZIM example.
/// Restrictions: Currently only one instance is supported, repeated calls will return [nil].
/// Caution:
/// 1. Currently, the [createWithAppConfig:] function can only create one instance at most. If it is called multiple times, only the first one will return a valid instance, and the rest will be [nil]. The developer should save the ZIM instance by himself, and ensure that the life cycle of the instance is available in the process of using the ZIM business function; or after calling [createWithAppConfig:], he can use [getInstance] to obtain its singleton object and call other member functions.
/// 2. If you use this function to create an instance, you must pass in both AppID and AppSign (exclude Web platform).
/// Scope of impact: Failure to call this function will prevent other member functions from being called.
/// Platform differences: When calling this function on the Android platform, in addition to the appID, the Application class object must also be passed in.
///
/// @param appConfig ZIMAppConfig
+ (nullable ZIM *)createWithAppConfig:(ZIMAppConfig *)appConfig
    // clang-format off
    NS_SWIFT_NAME(create(with:));
// clang-format on

/// Get the ZIM singleton object.
///
/// Available since: 2.3.0 and above.
/// Description: Get the ZIM singleton object for subsequent calls to other member functions.
/// When to call: You must call [createWithAppConfig:] to create an instance before calling this function to obtain a singleton object, otherwise it will return [nil].
/// Related APIs: [createWithAppConfig:].
+ (nullable ZIM *)getInstance
    // clang-format off
    NS_SWIFT_NAME(shared());
// clang-format on

/// Set ZIM advanced configuration.
///
/// When you need to customize the set advanced configurations, you need to call this function.
/// It must be set before calling [createWithAppConfig:] to take effect. If it is set after [createWithAppConfig:], it will take effect at the next [createWithAppConfig:].
///
/// @param key Configuration Key
/// @param value Configuration value
+ (void)setAdvancedConfigWithKey:(NSString *)key
                           value:(NSString *)value
    // clang-format off
    NS_SWIFT_NAME(setAdvancedConfig(key:value:));
// clang-format on

/// Set geofence-related configurations.
///
/// Available since: 2.12.0 and above.
/// Description: Geofencing means that instant messaging data transmission is limited to a certain area to meet regional data privacy and security regulations, that is, to restrict access to communication services in a specific area.
/// When to call: The [setGeofencingConfigWithAreaList:type:] interface needs to be called before the [createWithAppConfig:] interface.
/// Restrictions: If you need to use this function, please contact ZEGO technical support.
/// Caution: If you need to update geo fencing information, please call the [destroy] interface to destroy the current ZIM instance, and then call this interface.
///
/// @param areaList Geofencing area list
/// @param type Geofencing type
+ (BOOL)setGeofencingConfigWithAreaList:(NSArray<NSNumber *> *)areaList
                                   type:(ZIMGeofencingType)type
    // clang-format off
    NS_SWIFT_NAME(setGeofencingConfig(with:type:));
// clang-format on

///  Set log related configuration.
///
/// Available since: 1.1.0 and above.
/// Description: Set log related configuration, including log path and log size. Since there is a default log path inside the SDK, unless the developer has a strong need to customize the log path, it is generally not recommended that customers set it by themselves.
/// Default value:
/// Android: /storage/Android/data/[packageName]/files/ZIMLogs
/// iOS: ~/Library/Caches/ZIMLogs
/// macOS: (sandbox) ~/Library/Containers/[Bundle ID]/Data/Library/Caches/ZIMLogs /; (non-sandbox) ~/Library/Caches/ZIMLogs
/// Windows: C:/Users/[Your UserName]/AppData/[App Name]ZEGO.SDK/ZIMLogs
/// When to call: It must be called before [createWithAppConfig:].
/// Caution: If the developer calls after [createWithAppConfig:], the SDK will save this configuration until the next time [createWithAppConfig:] takes effect.
/// Life cycle: Set before calling [createWithAppConfig:], and take effect when calling [createWithAppConfig:]. If the developer does not set a new log configuration in the next [createWithAppConfig:], the previous configuration will still take effect.
/// Platform differences: The default path of different platforms is different, please refer to the default value.
/// Related APIs: For details, please refer to https://doc-zh.zego.im/faq/IM_sdkLog?product=IM&platform=all.
///
/// @param config Custom log configuration
+ (void)setLogConfig:(ZIMLogConfig *)config
    // clang-format off
    NS_SWIFT_NAME(setLogConfig(_:));
// clang-format on

/// Set cache related configuration.
///
/// Available since: 1.1.0 and above.
/// Description: Example Set the SDK cache file path. Because the SDK has a default path, it is generally not recommended that you set your own path unless there is a strong need to do so.
/// Default value: Android：/storage/Android/data/[packageName]/files/ZIMCaches
/// iOS: ~/Library/Caches/ZIMCaches
/// macOS: （sandbox）~/Library/Containers/[Bundle ID]/Data/Library/Caches/ZIMCaches / ~/Library/Caches/ZIMCaches
/// Windows: C:\Users\[Your UserName]\AppData\[App Name]ZEGO.SDK\ZIMCaches
/// When to call: It must be called before [createWithAppConfig:].
/// Caution: If the developer calls after [createWithAppConfig:], the SDK saves the configuration until it takes effect the next time [createWithAppConfig:] is invoked.
/// Related callbacks: In addition to getting the login result in the callback parameter, the developer will also receive the [zim:connectionStateChanged:event:extendedData:] callback during the login request and after the login is successful/failed to determine the current user's login status.
/// Life cycle: Set before calling [createWithAppConfig:] and takes effect when calling [createWithAppConfig:]. If the developer does not set the new caches configuration the next time [createWithAppConfig:] is created, the previous configuration will still take effect.
/// Platform differences: The default path varies with platforms. Please refer to the default value.
///
/// @param config Custom cache configuration
+ (void)setCacheConfig:(ZIMCacheConfig *)config
    // clang-format off
    NS_SWIFT_NAME(setCacheConfig(_:));
// clang-format on

/// Set a custom GCD dispatch queue.
///
/// Description: Set a custom GCD dispatch queue. Only valid on OC platform.
+ (void)setCustomDispatchQueue:(nonnull dispatch_queue_t)queue;

/// Destroy the ZIM instance.
///
/// Available since: 1.1.0 and above.
/// Description: Release the resources used by the ZIM instance. This function must be called to release the occupied memory resources when ZIM is no longer needed, otherwise a memory leak may occur.
/// When to call: call when ZIM is no longer needed, usually before emptying the ZIM object.
/// Caution: After calling this function, ZIM internal functions can no longer be used, and all callback notifications will no longer be triggered. If you need to continue using the ZIM function, please call [createWithAppConfig:] again to create a new instance.
- (void)destroy
    // clang-format off
    NS_SWIFT_NAME(destroy());
// clang-format on

/// Set the event notification callbacks that need to be handled. If the eventHandler is set to [nil], all the callbacks set previously will be cleared.
///
/// Available since: 1.1.0 and above.
/// Description: Set event notification callback, pass [nil] to clear the set callback.
/// When to call: After calling [createWithAppConfig:] to create an instance, this function must be called through the instance.
/// Caution: If the developer calls this function multiple times, it will **overwrite** the callback set by the last call to this function.
/// Life cycle: Set this function after calling [createWithAppConfig:], and you can receive ZIM-related event notifications normally; after calling [destroy], you will no longer receive any event notifications.
///
/// @param handler Event notification callback object
- (void)setEventHandler:(nullable id<ZIMEventHandler>)handler
    // clang-format off
    NS_SWIFT_NAME(setEventHandler(_:));
// clang-format on

/// Upload log and call after setting up log path.
///
/// Available since: 1.2.0 and above.
/// Description: By default, the SDK will create and print log files in the default directory of the App. By default, the maximum value of each log file is 5MB, and the three log files are written in a cycle. When this function is called, the SDK automatically packages and uploads the log file to the ZEGO server.
/// Use cases: Developers can provide business "feedback" channels in the App. When user feedback problems belong to ZEGO SDK, they can call this function to upload the local log information of SDK and contact ZEGO technical support to help locate user problems.
/// When to call: It must be after calling [createWithAppConfig:] to create an instance.
/// Restrictions: If this interface is invoked repeatedly within 10 minutes, only the last invocation takes effect.
/// Caution: If you call [destroy] or exit the App too quickly after calling this interface to upload logs, it may fail. You are advised to wait a few seconds and then call [destroy] or exit the App after receiving the callback for successful upload.
/// Related callbacks: Developers can get the upload results through the callback parameter.
///
/// @param callback Developers can set this callback to receive the results of log uploads.
- (void)uploadLog:(ZIMLogUploadedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(uploadLog(_:));
// clang-format on

/// Login, you must log in before using all functions.
///
/// Available since: 2.13.0 and above.
/// Description: Log in to the ZIM service. [loginWithUserID:config:callback:] is the most important step of the ZIM function. You need to log in before using any other functions.
/// When to call: This function must be called after calling [createWithAppConfig:] to create an instance and before calling other instance functions.
/// Caution: Before using ZIM's single chat, room, message sending and receiving functions, you must first call this function to log in, and the UI can be displayed to the user through the login result.
/// Privacy statement: remind users not to pass in sensitive information involving personal privacy in the userID parameter, including but not limited to mobile phone number, ID number, passport number, real name, etc.
/// Related callbacks: In addition to getting the login result in the callback parameter, the developer will also receive the [zim:connectionStateChanged:event:extendedData:] callback during the login request and after the login is successful/failed to determine the current user's login status.
/// FAQ: How is the RTC login different from ZEGO's? RTC login refers to the login to the room, ZIM login to the account.
/// References: For details, please refer to Authentication (https://docs.zegocloud.com/article/13772).
///
/// @param userID Used to identify user information, the unique ID of the user.
/// @param config Various parameters used for specific login actions.
/// @param callback Developers can set this callback to receive the status of the login.
- (void)loginWithUserID:(NSString *)userID
                 config:(ZIMLoginConfig *)config
               callback:(ZIMLoggedInCallback)callback
    // clang-format off
    NS_SWIFT_NAME(login(with:config:callback:));
// clang-format on

/// Log out of ZIM service.
///
/// Available since: 1.1.0 or above.
/// Description: Log out of the ZIM service.
/// Use cases: This function must be called from the instance after it has been created by calling [createWithAppConfig:].
/// When to call: After invoking [logout], you can no longer use ZIM's chat, room, send and receive, and other functions. To use the ZIM service again, the developer must call [loginWithUserID:config:callback:] to login again.
/// Caution: Upon logout, the developer will receive the [zim:connectionStateChanged:event:extendedData:] callback with the login state being [Disconnected].
- (void)logout
    // clang-format off
    NS_SWIFT_NAME(logout());
// clang-format on

/// Update the authentication token.
///
/// Available since: 1.1.0 or above.
/// Description: Update the authentication token so that the authentication token can be updated in time after it expires, so as to continue to use ZIM functions normally.
/// Use cases: When you need to create a multi-person chat scene, you can create and join a room by this API.
/// When to call: This function must be called through the instance after calling [createWithAppConfig:] to create the instance.
/// Life cycle: The life cycle of this function depends on the validity period of the authentication token, which is determined by the developer business.
/// References: For details, please refer to the Token generation documentation.
/// Caution: After the developer receives the [zim:tokenWillExpire:] callback, the developer needs to request the authentication server to regenerate a token in time.
///
/// @param token The token issued by the developer's business server, used to ensure security. The generation rules are detailed in ZEGO document website.
/// @param callback Callback of the renewing token result.
- (void)renewToken:(NSString *)token
          callback:(ZIMTokenRenewedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(renewToken(_:callback:));
// clang-format on

/// Call the experimental API.
///
/// ZEGO provides some technical previews or special customization functions in ZIM business through this API. If you need to get the use of the function or the details, please consult ZEGO technical support.
///
/// @param params Parameters in the format of a JSON string, please consult ZEGO technical support for details.
/// @param callback The result of called the experimental API.
- (void)callExperimentalAPIWithParams:(NSString *)params
                             callback:(ZIMExperimentalAPICalledCallback)callback
    // clang-format off
    NS_SWIFT_NAME(callExperimentalAPI(with:callback:));
// clang-format on

/// Update user's user name.
///
/// Available since: 2.2.0 or above.
/// Description: After user logs in, calling this interface could update the user's own user name.
/// When to call: After the user is logged in.
/// Caution: This interface does not support modifying user names in rooms.
/// Privacy statement: Try not to pass in sensitive information involving personal privacy, including but not limited to mobile phone numbers, ID numbers, passport numbers, real names, etc.
/// Related callbacks: [ZIMUserNameUpdatedCallback].
/// Related APIs: [updateUserExtendedData:callback:] and [queryUsersInfo:config:callback:].
///
/// @param userName User name , It is customized by the developer. For version 2.0.0 and onwards, the string has a maximum length of 256 bytes.
/// @param callback The callback of the update user name.
- (void)updateUserName:(NSString *)userName
              callback:(ZIMUserNameUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateUserName(_:callback:));
// clang-format on

/// Update user's avatar URL.
///
/// Available since: 2.3.0 and above.
/// Description: After the user logs in, calling this interface can set or update the user's own user avatar URL.
/// When to call: After the user logs in.
/// Caution: The user avatar itself needs to be stored by the developer, and ZIM only saves its user information as a pass-through URL.
/// Restrictions: There is no limit on special characters and a maximum of 500 bytes.
/// Related callbacks: [ZIMUserAvatarUrlUpdatedCallback].
/// Related APIs: [queryUsersInfo:config:callback:].
///
/// @param userAvatarUrl User avatar URL wanted to changed to.
/// @param callback Callback for user profile picture update.
- (void)updateUserAvatarUrl:(NSString *)userAvatarUrl
                   callback:(ZIMUserAvatarUrlUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateUserAvatarUrl(_:callback:));
// clang-format on

/// Update user's user extended data.
///
/// Available since: 2.2.0 or above.
/// Description: After user logs in, calling this interface could update the user's own user extended data.
/// When to call: After the user is logged in.
/// Privacy statement: Try not to pass in sensitive information involving personal privacy, including but not limited to mobile phone numbers, ID numbers, passport numbers, real names, etc.
/// Related callbacks: [ZIMUserExtendedDataUpdatedCallback].
/// Related APIs: [updateUserName:callback:] and [ queryUsersInfo:config:callback: ].
///
/// @param extendedData User extended data wanted to changed to .
/// @param callback The callback of the update user extended data.
- (void)updateUserExtendedData:(NSString *)extendedData
                      callback:(ZIMUserExtendedDataUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateUserExtendedData(_:callback:));
// clang-format on

/// Update user's custom rule of offline push.
///
/// Available since: 2.15.0 and later versions.
/// Description: This interface is used to modify the custom rule of offline push for the current user.
/// Use cases: For example, in the multi-terminal login scenario, the developer hopes that when the desktop is online, the mobile terminal does not want to receive offline push. In this scenario, the interface can be invoked to achieve this function. It can also be used to configure the notification switches (new message notification, message notification, and call notification) and the do-not-disturb rule on the personal settings page.
/// When to call: You can call it after you log in and the network is in good condition.
/// Caution: The interface will be fully updated with the member properties of the input object each time the interface is called. To modify a single item, query the full rule first via querySelfUserInfo and then submit the modified copy. After the interface is successfully invoked, all ends will receive onUserRuleUpdate notifying the user that the rule has been updated.
/// Related callbacks: onUserRuleUpdate、ZIMUserOfflinePushRuleUpdatedCallback
/// Related APIs: querySelfUserInfo
///
/// @param offlinePushRule The user pushes the rule information offline, and the interface will be fully updated with the member properties of the input object each time the interface is called.
/// @param callback The callback of the update user offline push rule.
- (void)updateUserOfflinePushRule:(ZIMUserOfflinePushRule *)offlinePushRule
                         callback:(ZIMUserOfflinePushRuleUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateUserOfflinePushRule(_:callback:));
// clang-format on

/// It is used to update the user-defined status.
///
/// Available since: 2.20.0 and later.
/// Description: You can define the status, such as DND and Busy, based on your service requirements.
/// Use cases: After login, call the interface to modify the current user's custom status as "do not disturb", "busy" and other states.
/// When to call: After an online login and a network connection exists.
/// Restrictions: 1 time/second
/// Related callbacks: After the interface is successfully invoked to update the user-defined status, other devices that are logged in to multiple devices and users who subscribe to the current user status through subscribeUsersStatus receive onUserStatusUpdated and updates the user-defined status of the current user.
///
/// @param customStatus User custom status.
/// @param callback Callback for updating user custom status.
- (void)updateUserCustomStatus:(NSString *)customStatus
                      callback:(ZIMUserCustomStatusUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateUserCustomStatus(_:callback:));
// clang-format on

/// Update user's custom status.
///
/// Use cases: After login, call the interface to modify the current user's custom status as 'do not disturb', 'busy' and other states.
/// When to call: After an online login and a network connection exists.
/// Related callbacks: After the interface is successfully invoked to update the user-defined status, other devices that are logged in to multiple devices and users who subscribe to the current user status through subscribeUsersStatus receive onUserStatusUpdated and updates the user-defined status of the current user.
///
/// @param customStatus User custom status.
/// @param config Config of user custom status.
/// @param callback Callback for updating user custom status.
- (void)updateUserCustomStatus:(NSString *)customStatus
                        config:(nullable ZIMUserCustomStatusUpdateConfig *)config
                      callback:(ZIMUserCustomStatusUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateUserCustomStatus(_:config:callback:));
// clang-format on

/// Update the number of iOS offline notification badges.
///
/// Available since: 2.28.0 or above.
/// Description: This API updates the APP badge count on the current user’s mobile clients. It applies to the user on mobile devices where they have logged in.
/// Use cases: In multi-device login scenarios, after the developer clears unread counts (or when unread counts change) on desktop or web, and wants mobile users’ APP badge counts to reflect and sync to the corresponding value, this API can be called to achieve that.
/// When to call: After login, with a good network connection, and when the total unread count changes. It only needs to be called on non-mobile platforms that do not support ZPNs (such as desktop and web).
/// Caution: After a successful call, the APP badge value will be updated to the specified value on all offline mobile clients where the user has logged in.
/// Related callbacks: [ZIMUserBadgeUpdatedCallback].
///
/// @param badge The user’s expected APP badge value.
/// @param callback Callback for updating user badge.
- (void)updateUserBadge:(int)badge
               callback:(ZIMUserBadgeUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateUserBadge(_:callback:));
// clang-format on

/// Query user information.
///
/// Available since: 2.3.0 or above.
/// Description: Through this interface, you can query and obtain the corresponding UserInfo by userID.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [ZIMUsersInfoQueriedCallback].
/// Restrictions: No more than 10 userids can be queried by invoking the interface at a time. If the interface is invoked multiple times within 10 seconds, the total number of userids queried cannot exceed 10.
///
/// @param userIDs userID list.
/// @param config Query user information configuration.
/// @param callback Callback for querying user information returns the query result.
- (void)queryUsersInfo:(NSArray<NSString *> *)userIDs
                config:(ZIMUsersInfoQueryConfig *)config
              callback:(ZIMUsersInfoQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryUsersInfo(by:config:callback:));
// clang-format on

/// Query the user statuses of other users.
///
/// Available since: 2.18.0
/// Description: Query the user statuses of other users.
/// Use cases: When you do not need to continuously follow the user statuses of certain users but only need to obtain their user statuses once, you can use this method.
/// When to call: Can be called after login and when the network conditions are good.
/// Caution: The query targets can not include unregistered users.
/// Related callbacks: ZIMUsersStatusQueriedCallback.
///
/// @param userIDs User ID list.
/// @param callback Callback for querying user status.
- (void)queryUsersStatusByUserIDs:(NSArray<NSString *> *)userIDs
                         callback:(ZIMUsersStatusQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryUsersStatus(by:callback:));
// clang-format on

/// Query user information and user rules.
///
/// Available since: 2.15.0 .
/// Description: Query information about the current user and user rules. In offline state, you can query local data.
/// Use cases: If you need to display the user information and rules, you can invoke the query, for example, to enter the personal page of the current user.
/// When to call: Call after login.
/// Restrictions: ZIMSelfUserInfoQueriedCallback、userInfoUpdated、userRuleUpdated
///
/// @param callback Callback for querying user information returns the query result.
- (void)querySelfUserInfo:(ZIMSelfUserInfoQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(querySelfUserInfo(_:));
// clang-format on

/// Subscribe to the user status of other users
///
/// Available since: 2.18.0
/// Description: Subscribing to the user status of other users through this interface.
/// Use cases: When you enter the group/room/friends list and need to know which room/group members/friends are online, subscribe through this interface. When the user status of these users is updated successfully, the [zim:userStatusUpdated:] interface is updated.
/// When to call: Can be called when the login is successful and the network conditions are good.
/// Restrictions: The maximum number of subscribers is 100. By default, a single user can subscribe to a maximum of 3000 users. When the number of subscribers reaches the upper limit, the new subscribers will overwrite the original subscribers.
/// Caution: You cannot subscribe to the current login user through this interface. The subscribed user must be registered.
/// Related callbacks: [ZIMUsersStatusSubscribedCallback],[zim:userStatusUpdated:]
/// Related APIs: [unsubscribeUsersStatus:callback:]
///
/// @param userIDs User ID list.
/// @param config Configuration for subscribing to user status.
/// @param callback Callback for subscribing to user status.
- (void)subscribeUsersStatus:(NSArray<NSString *> *)userIDs
                      config:(ZIMUserStatusSubscribeConfig *)config
                    callback:(ZIMUsersStatusSubscribedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(subscribeUsersStatus(_:config:callback:));
// clang-format on

/// This command is used to batch unsubscribe the target users in the current user subscription list.
///
/// Available since: 2.18.0
/// Description: Batch unsubscribe the target user in the current user subscription list.
/// Use cases: In non-multi-terminal login scenarios, when you leave a room or group, if you no longer follow the user status of the room or group members for a short period of time, and you have subscribed to the user status of the room or group members when you enter the room or group, you can unsubscribe through this interface.
/// When to call: Called after login and when the network is in good condition.
/// Restrictions: The maximum number of userids passed in at a time is 100.
/// Caution: You cannot cancel a user that is not in the current user subscription list.
/// Related callbacks: ZIMUsersStatusUnsubscribedCallback.
/// Related APIs: subscribeUsersStatus、queryUsersStatus、querySubscribedUserStatusList.
///
/// @param userIDs User ID list.
/// @param callback Callback for unsubscribing from user status.
- (void)unsubscribeUsersStatus:(NSArray<NSString *> *)userIDs
                      callback:(ZIMUsersStatusUnsubscribedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(unsubscribeUsersStatus(_:callback:));
// clang-format on

/// This command is used to query the user status subscription list of the current user.
///
/// Available since: 2.18.0
/// Description: This command is used to query the user status subscription list of the current user.
/// Use cases: Through this interface, you can obtain the local cache of the user status subscription list of the current user, so that you can know which users the current user has subscribed to, obtain the subscription expiration time of the subscriber, and obtain the status data of the subscriber when it changed last time.
/// When to call: It can be called after login, regardless of network status.
/// Restrictions: The data obtained is the local cache of the SDK. When the network conditions are good after login, the SDK periodically synchronizes data to the background.
/// Related callbacks: ZIMSubscribedUserStatusListQueriedCallback、subscribeUsersStatus、unsubscribeUsersStatus.
/// Related APIs: subscribeUsersStatus、unsubscribeUsersStatus.
///
/// @param config Configuration for querying subscribed user status list.
/// @param callback Callback for querying subscribed user status list.
- (void)querySubscribedUserStatusListWithConfig:(ZIMSubscribedUserStatusQueryConfig *)config
                                       callback:(ZIMSubscribedUserStatusListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(querySubscribedUserStatusList(with:callback:));
// clang-format on

/// Query the conversation list.
///
/// Available since: 2.0.0 and above.
/// Description: This method displays the session list of the logged in user.
/// Use cases: This interface can be invoked to get the data source when you need to display an existing message session after logging in.
/// When to call: Can be invoked after login.
/// Restrictions: There is no limit to the frequency of use, available after login, unavailable after logout.
/// Caution: NextConversation is the riveting point of the query message, which can be [nil] for the first query. In subsequent query, the earliest conversation can be used as nextConversation to query earlier sessions. In paging query, Count in [ZIMConversationQueryConfig *] fill each pull the number of sessions.
/// Related callbacks: [ZIMConversationListQueriedCallback].
/// Related APIs: [deleteConversation:conversationType:config:callback:] Deletes the session. [clearConversationUnreadMessageCount:conversationType:callback:] clear session readings.
///
/// @param config Configuration for session queries.
/// @param callback Callback for session query.
- (void)queryConversationListWithConfig:(ZIMConversationQueryConfig *)config
                               callback:(ZIMConversationListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryConversationList(with:callback:));
// clang-format on

/// Query the conversation list.
///
/// Use cases: This interface can be invoked to get the data source when you need to display an existing message session after logging in.
/// When to call: Can be invoked after login.
/// Caution: NextConversation is the riveting point of the query message, which can be [nil] for the first query. In subsequent query, the earliest conversation can be used as nextConversation to query earlier sessions. In paging query, Count in ZIMConversationQueryConfig fill each pull the number of sessions.
/// Related callbacks: ZIMConversationListQueriedCallback.
/// Related APIs: deleteConversation Deletes the session. clearConversationUnreadMessageCount clear session readings.
///
/// @param config Configuration for session queries.
/// @param option Filter options for session queries.
/// @param callback Callback for session query.
- (void)queryConversationListWithConfig:(ZIMConversationQueryConfig *)config
                                 option:(nullable ZIMConversationFilterOption *)option
                               callback:(ZIMConversationListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryConversationList(with:option:callback:));
// clang-format on

/// Query a conversation by conversation ID and conversation type.
///
/// Available since: 2.8.0 and above.
/// Description: This method displays the session list of the logged in user.
/// Use cases: When you need to know the relevant information of the specified conversation, you can call this interface to obtain the data source.
/// When to call: Can be invoked after login.
/// Restrictions: There is no limit to the frequency of use, available after login, unavailable after logout.
/// Related callbacks: [ZIMConversationQueriedCallback].
///
/// @param conversationID Conversation ID.
/// @param conversationType Conversation type.
/// @param callback Callback for querying conversation.
- (void)queryConversation:(NSString *)conversationID
         conversationType:(ZIMConversationType)conversationType
                 callback:(ZIMConversationQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryConversation(by:conversationType:callback:));
// clang-format on

/// Query the specified conversations in batches.
///
/// Available since: 3.2.0 and above.
/// Description: This method queries multiple specified conversations at once based on a list of conversation base info.
/// Use cases: When you need to know the information of multiple specified conversations at once, you can call this interface to obtain the data source instead of calling [queryConversation:conversationType:callback:] multiple times.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Restrictions: A maximum of 100 conversations can be queried at a time. Available after login, unavailable after logout.
/// Caution: The conversations queried successfully are returned through conversations in the callback, and the conversations that failed to be queried are returned through errorConversationInfos, so that developers can retry or degrade accordingly.
/// Related callbacks: The query result is obtained through the [ZIMConversationsQueriedCallback] callback.
/// Related APIs: [queryConversation:conversationType:callback:] queries a single conversation. [queryConversationListWithConfig:callback:] queries the conversation list.
///
/// @param conversationInfos The list of conversation base info to be queried.
/// @param callback Callback for querying conversations in batches.
- (void)queryConversationsByConversationInfos:
            (NSArray<ZIMConversationBaseInfo *> *)conversationInfos
                                     callback:(ZIMConversationsQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryConversations(by:callback:));
// clang-format on

/// Query the conversation pinned list.
///
/// Available since: 2.8.0 and above.
/// Description: This method displays the pinned conversation list of the logged in user.
/// Use cases: This interface can be invoked to get the data source when you need to display an existing pinned message conversation after logging in.
/// When to call: Can be invoked after login.
/// Restrictions: There is no limit to the frequency of use, available after login, unavailable after logout.
/// Caution: NextConversation is the riveting point of the query message, which can be [nil] for the first query. In subsequent query, the earliest conversation can be used as nextConversation to query earlier sessions. In paging query, Count in [ZIMConversationQueryConfig *] fill each pull the number of sessions.
///
/// @param config Configuration for session queries.
/// @param callback Callback for conversation pinned list query.
- (void)queryConversationPinnedListWithConfig:(ZIMConversationQueryConfig *)config
                                     callback:(ZIMConversationPinnedListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryConversationPinnedList(with:callback:));
// clang-format on

/// Modify the conversation pinned state.
///
/// Available since: 2.8.0 and above.
/// Description: This method can modify the pinned state of the specified conversation of the logged-in user.
/// Use cases: You can call this interface when you need to modify the pinned state of a conversation.
/// When to call: Can be invoked after login.
/// Restrictions: Available after login, unavailable after logout.
/// Related callbacks: [ZIMConversationPinnedStateUpdatedCallback].
///
/// @param isPinned Whether the conversation is pinned, [YES] is pinned, [NO] is unpinned.
/// @param conversationID Conversation ID.
/// @param conversationType Conversation type.
/// @param callback Callback for updating the pinned state of the conversation.
- (void)updateConversationPinnedState:(BOOL)isPinned
                       conversationID:(NSString *)conversationID
                     conversationType:(ZIMConversationType)conversationType
                             callback:(ZIMConversationPinnedStateUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateConversationPinnedState(_:conversationID:conversationType:callback:));
// clang-format on

/// delete the conversation.
///
/// Available since: 2.0.0 and above.
/// Description: This interface is invoked when a session needs to be deleted. All members in the session can invoke this interface.
/// Use cases: You can invoke this interface implementation to delete an entire session when it is no longer needed.
/// When to call: his parameter is invoked when a session needs to be deleted and can be invoked after a ZIM instance is created. The call takes effect after login and becomes invalid after logout.
/// Scope of impact: A successful call triggers the deleteConversation callback. If the deleted conversation contains unread messages, the [zim:conversationTotalUnreadMessageCountUpdated:] callback is triggered.
/// Related callbacks: [ZIMConversationDeletedCallback]
///
/// @param conversationID conversationID.
/// @param conversationType conversationtype.
/// @param config delete the session's configuration.
/// @param callback Callback for the result of deleting the conversation.
- (void)deleteConversation:(NSString *)conversationID
          conversationType:(ZIMConversationType)conversationType
                    config:(ZIMConversationDeleteConfig *)config
                  callback:(ZIMConversationDeletedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(deleteConversation(by:conversationType:config:callback:));
// clang-format on

/// delete all conversations.
///
/// Available since: 2.12.0 and above.
/// Description: This interface is invoked when all conversations needs to be deleted. All members in conversations can invoke this interface.
/// Use cases: If you want to delete all conversations when they are no longer needed, you can call this interface implementation.
/// When to call: his parameter is invoked when conversations needs to be deleted and can be invoked after a ZIM instance is created. The call takes effect after login and becomes invalid after logout.
/// Scope of impact: If deleted conversations include unread message will trigger the [zim:conversationTotalUnreadMessageCountUpdated:] callback, the call is successful at login, and the other end will trigger [zim:conversationsAllDeleted:] callback.
/// Related callbacks: [ZIMConversationsAllDeletedCallback]
///
/// @param config delete all conversation's configuration.
/// @param callback Callback to delete all conversations.
- (void)deleteAllConversationsWithConfig:(ZIMConversationDeleteConfig *)config
                                callback:(ZIMConversationsAllDeletedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(deleteAllConversations(with:callback:));
// clang-format on

/// clear session unreads.
///
/// Available since: 2.0.0 and above.
/// Description: Used to clear unread for the current user target session.
/// Use cases: This interface is called when a chat page is entered from a session and the original message readings of the session need to be cleared.
/// When to call: Called when a target needs to be cleared without readings.
/// Restrictions: Valid after login, invalid after logout.
/// Scope of impact: Calling this method will trigger a total readings not updated callback [zim:conversationTotalUnreadMessageCountUpdated:], would trigger a session to update callbacks [zim:conversationChanged:].
/// Related callbacks: [ZIMConversationUnreadMessageCountClearedCallback].
/// Related APIs: [zim:conversationTotalUnreadMessageCountUpdated:]、[zim:conversationChanged:].
///
/// @param conversationID conversationID.
/// @param conversationType conversation type.
/// @param callback Callback to remove session unreads.
- (void)clearConversationUnreadMessageCount:(NSString *)conversationID conversationType:(ZIMConversationType)conversationType callback:(ZIMConversationUnreadMessageCountClearedCallback)callback
// clang-format off 
NS_SWIFT_NAME(clearConversationUnreadMessageCount(for:conversationType:callback:));
// clang-format on

/// clear all conversations unreads.
///
/// Available since: 2.12.0 and above.
/// Description: Used to clear unread for all conversations.
/// Use cases: You can call this interface when you need to clear all unread conversations to zero.
/// When to call: Called when all conversation readings need to be cleared.
/// Restrictions: Valid after login, invalid after logout.
/// Scope of impact: Calling this method will trigger a total readings not updated callback [zim:conversationTotalUnreadMessageCountUpdated:].
/// Related callbacks: [ZIMConversationTotalUnreadMessageCountClearedCallback].
/// Related APIs: [zim:conversationTotalUnreadMessageCountUpdated:].
///
/// @param callback Callback to remove all conversation unreads.
- (void)clearConversationTotalUnreadMessageCount:
    (ZIMConversationTotalUnreadMessageCountClearedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(clearConversationTotalUnreadMessageCount(_:));
// clang-format on

/// Query the conversations total unread message count by config.
///
/// Available since: 2.17.0 and above.
/// Description: his method can query the total number of unread messages in the conversations of the logged-in user according to the configuration items.
/// Use cases: This interface can be invoked to get the data source when you need to display an existing message conversation after logging in.
/// When to call: Can be called after logging in.
/// Restrictions: There is no limit on the frequency of use; it is available after logging in and not available after logging out.
/// Related callbacks: [ZIMConversationTotalUnreadMessageCountQueriedCallback].
///
/// @param config Configuration for querying the total unread count of the conversation.
/// @param callback Callback to query the total unread count of the conversation.
- (void)
    queryConversationTotalUnreadMessageCountWithConfig:
        (ZIMConversationTotalUnreadMessageCountQueryConfig *)config
                                              callback:
                                                  (ZIMConversationTotalUnreadMessageCountQueriedCallback)
                                                      callback
    // clang-format off
    NS_SWIFT_NAME(queryConversationTotalUnreadMessageCount(with:callback:));
// clang-format on

/// Set the conversation notification state.
///
/// Available since: 2.0.0 and above.
/// Description: This method enables DND by selecting whether the unread of the target session is updated when a message is received. For conversations where Do Not Disturb is enabled, offline push notifications for that conversation are generally not received, unless the conversation is a group chat, the message sender has mentioned the current user, and the isNotifyMentionedUsers property in ZIMMessageSendConfig is set to true. In that case, the user will receive offline push notifications for that conversation.
/// Use cases: If the user selects MESSAGE DO not Disturb (DND), the user can call the corresponding method.
/// Default value: Message DND is disabled by default.
/// When to call: If the target session exists after login, invoke this interface if you want to enable the DND status of the target session.
/// Restrictions: Valid after login, invalid after logout.
/// Scope of impact: After the DND state is enabled, receiving messages is not triggered [conversationTotalUnreadMessageCountUpdated]。
/// Related callbacks: [ZIMConversationNotificationStatusSetCallback]。
/// Related APIs: [conversationTotalUnreadMessageCountUpdated]。
///
/// @param status the session notification state.
/// @param conversationID Conversation ID. Currently, only "group" conversations and "peer"(only for 2.14.0 or above version)  conversations can be set by notification state.
/// @param conversationType Conversation type, such as peer, group, etc.
/// @param callback Callback to set session notification status.
- (void)setConversationNotificationStatus:(ZIMConversationNotificationStatus)status
                           conversationID:(NSString *)conversationID
                         conversationType:(ZIMConversationType)conversationType
                                 callback:(ZIMConversationNotificationStatusSetCallback)callback
    // clang-format off
    NS_SWIFT_NAME(setConversationNotificationStatus(_:conversationID:conversationType:callback:));
// clang-format on

/// Sets all received receipts for the conversation as read.
///
/// Available since: 2.5.0 and above.
/// Description: Set all received receipts of the conversation to be read.
/// Use cases: Set all received receipt messages in the entire conversation to be read, and the sender of the message receipt in the conversation will receive the [zim:conversationMessageReceiptChanged:] callback from ZIMEventHandler.
/// When to call: It can be called after login. It is recommended to call before entering the message list page. In the message list page, it is recommended to call [sendMessageReceiptsRead:conversationID:conversationType:callback:] to batch set the messages that need to be read.
/// Caution: Only single chat conversation are allowed.
/// Related callbacks: [ZIMConversationMessageReceiptReadSentCallback].
/// Related APIs: [sendMessageReceiptsRead:conversationID:conversationType:callback:], [sendMessage:toConversationID:conversationType:config:notification:callback:].
///
/// @param conversationID Conversation ID.
/// @param conversationType Conversation type, such as peer, group, etc.
/// @param callback Callback to set all received receipts of the conversation to be read.
- (void)sendConversationMessageReceiptRead:(NSString *)conversationID conversationType:(ZIMConversationType)conversationType callback:(ZIMConversationMessageReceiptReadSentCallback)callback
// clang-format off 
NS_SWIFT_NAME(sendConversationMessageReceiptRead(for:conversationType:callback:));
// clang-format on

/// Set a conversation draft.
///
/// Available since: 2.14.0 and above.
/// Description: When you need to set a draft for a session, call this interface, and members of the session can call this interface.
/// Use cases: This interface can be invoked when you need to temporarily save the text message that the user is editing but has not yet sent.
/// When to call: Call when you need to set session draft, call after creating ZIM instance, take effect after login, invalid after logout.
/// Scope of impact: A successful call triggers the [zim:conversationChanged:] callback.
/// Related callbacks: [ZIMConversationDraftSetCallback]
///
/// @param draft Drafts that need to be set.
/// @param conversationID Conversation ID.
/// @param conversationType Conversation type, such as peer, group, etc.
/// @param callback Callback to set session draft.
- (void)setConversationDraft:(NSString *)draft
              conversationID:(NSString *)conversationID
            conversationType:(ZIMConversationType)conversationType
                    callback:(ZIMConversationDraftSetCallback)callback
    // clang-format off
    NS_SWIFT_NAME(setConversationDraft(_:conversationID:conversationType:callback:));
// clang-format on

/// Set the conversation marked status.
///
/// Available since: 2.17.0 and above.
/// Description: This method can set marks for the conversation.
/// Use cases: When you need to implement custom business logic based on conversation marks.
/// Default value: The conversation marks defaults to empty.
/// When to call: When logged in and a valid conversation exists, if you want to set or unset mark for the target conversation, call this interface.
/// Restrictions: The range for setting marks is [1, 20]. A maximum of 100 conversations are supported for marking at one time.
/// Related callbacks: [ZIMConversationMarkSetCallback]。
///
/// @param markType Mark value that needs to be set.
/// @param enable Whether to enable the mark value.
/// @param conversationInfos Conversation information list that needs to be set.
/// @param callback Callback to set conversation mark.
- (void)setConversationMark:(NSNumber *)markType
                     enable:(BOOL)enable
          conversationInfos:(NSArray<ZIMConversationBaseInfo *> *)conversationInfos
                   callback:(ZIMConversationMarkSetCallback)callback
    // clang-format off
    NS_SWIFT_NAME(setConversationMark(_:enable:conversationInfos:callback:));
// clang-format on

/// Set the extra data of conversations.
///
/// Available since: 3.3.0 and above.
/// Description: This method sets a custom JSON string for each conversation. It is delivered back on [ZIMConversation.extendedData] when the conversation list is queried or a conversation change notification is received, and it is independent of the conversation mark: setting or cancelling the mark does not clear the extra data.
/// Use cases: When you need to attach custom business data to a conversation.
/// Default value: The conversation extra data defaults to empty.
/// When to call: When logged in and a valid conversation exists, if you want to set the extra data of the target conversation, call this interface.
/// Restrictions: Only one-to-one and group conversations are supported; other conversation types (such as rooms) fail locally. The number of conversations and the length of extendedData are limited by the server side, and the SDK does not limit them locally. An empty list is rejected with a parameter error, and entries with the same conversation ID and type are merged into one.
/// Caution: Even when the error code is success (code is 0), the failed conversation list should still be checked, because entries rejected locally are reported there.
/// Related callbacks: [ZIMConversationExtendedDataSetCallback].
///
/// @param extendedDataList Conversation extra data list that needs to be set. An empty extendedData deletes the extra data of that conversation.
/// @param callback Callback to set conversation extra data.
- (void)setConversationExtendedData:(NSArray<ZIMConversationExtendedData *> *)extendedDataList
                           callback:(ZIMConversationExtendedDataSetCallback)callback
    // clang-format off
    NS_SWIFT_NAME(setConversationExtendedData(_:callback:));
// clang-format on

/// Set the timed message self-destruction duration for a conversation.
///
/// Available since: 3.0.0 and above.
/// Description: Call this API when you need messages in a conversation to be automatically destroyed after being sent. By default, all members in the conversation can call this API.
/// Use cases: This API can be used when users have higher sensitivity or security requirements in conversation chats.
/// When to call: Can be called after creating a ZIM instance. Takes effect after login and becomes invalid after logout.
/// Scope of impact: After a successful call, the setting takes effect for both the local and peer users in peer-to-peer conversations simultaneously, and for all members in group conversations.
/// Caution: In group chat scenarios, all group members can configure this setting by default. The permission can be restricted to group owners or administrators only.
/// Related callbacks: [ZIMConversationMessageDestructDurationSetCallback].
///
/// @param duration The message self-destruction duration to set for the conversation.
/// @param conversationID Conversation ID.
/// @param conversationType Conversation type, such as peer, group, etc.
/// @param callback Callback for the result of setting the conversation message self-destruction duration.
- (void)setConversationMessageDestructDuration:(int)duration
                                conversationID:(NSString *)conversationID
                              conversationType:(ZIMConversationType)conversationType
                                      callback:(ZIMConversationMessageDestructDurationSetCallback)
                                                   callback
    // clang-format off
    NS_SWIFT_NAME(setConversationMessageDestructDuration(_:conversationID:conversationType:callback:));
// clang-format on

/// Search local conversations on local messages.
///
/// Available since: 2.9.0 and above.
/// Description: This method is used for searching local conversations based on local messages.
/// Use cases: When there is a need to search conversations using keywords or other conditions, this API can be called for searching.
/// When to call: It should be invoked when there is a requirement to search conversations using keywords or other conditions.
/// Restrictions: effective after logging in and becomes invalid after logging out. Searching is not supported in room scenarios (conversationType=1).
/// Related callbacks: [ZIMConversationsSearchedCallback].
///
/// @param config Global search conversation config.
/// @param callback Callback of the search conversations result.
- (void)searchLocalConversationsWithConfig:(ZIMConversationSearchConfig *)config
                                  callback:(ZIMConversationsSearchedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(searchLocalConversations(with:callback:));
// clang-format on

/// send message.
///
/// Available since: 2.4.0 and above.
/// Description: This method can be used to send messages in single chat, room and group chat.
/// Use cases: When you need to send message to the target user, target message room, and target group chat after logging in, send it through this interface.
/// When to call: It can be called after login.
/// Restrictions: The interval between sending messages should be greater than 100ms. Available after login, unavailable after logout.
/// Related callbacks: [ZIMMessageSentCallback], [ZIMMessageSendNotification *], [zim:peerMessageReceived:info:fromUserID:], [zim:roomMessageReceived:info:fromRoomID:], [zim:groupMessageReceived:info:fromGroupID:], [zim:conversationChanged:], [zim:conversationTotalUnreadMessageCountUpdated:].
/// Related APIs: [queryHistoryMessageByConversationID:conversationType:config:callback:], [deleteAllMessageByConversationID:conversationType:config:callback:], [deleteMessages:conversationID:conversationType:config:callback:],[sendMediaMessage].
///
/// @param message The message to be sent.
/// @param toConversationID The conversation ID the message needs to be sent.
/// @param conversationType The conversation type the message needs to be sent.
/// @param config Related configuration for sending messages.
/// @param notification Related notifications when messages are sent.
/// @param callback Callback of the sending result of the message.
- (void)sendMessage:(ZIMMessage *)message
    toConversationID:(NSString *)toConversationID
    conversationType:(ZIMConversationType)conversationType
              config:(ZIMMessageSendConfig *)config
        notification:(nullable ZIMMessageSendNotification *)notification
            callback:(ZIMMessageSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(sendMessage(_:toConversationID:conversationType:config:notification:callback:));
// clang-format on

/// Download media file message content.
///
/// Available since: 2.19.0 and above.
/// Description: This method can be used to download the content of media messages, including the original image, large image, thumbnail image, file message, audio message, video message and the first frame of the image message.
/// Use cases: After the user receives a message, if the message is a media message, he can call this API to download its content.You cannot Download Network urls before 2.9.0.
/// When to call: can be invoked after logging in and receiving a media message.
/// Caution: If [sendMediaMessage] sends a network URL, SDK earlier than 2.9.0 cannot be downloaded through this interface.
/// Restrictions: If you download an external URL, you can only download a maximum of 200MB of resources. For configuration, please contact ZEGO technical support.
/// Related callbacks: [ZIMMediaDownloadedCallback], [ZIMMediaDownloadingProgress].
///
/// @param message The media message to download.
/// @param fileType Media file type.
/// @param config Download media file configuration.
/// @param progress Progress callback for downloading media files.
/// @param callback Result callback for downloading media files.
- (void)downloadMediaFileWithMessage:(ZIMMessage *)message
                            fileType:(ZIMMediaFileType)fileType
                              config:(ZIMMediaDownloadConfig *)config
                            progress:(ZIMMediaDownloadingProgress)progress
                            callback:(ZIMMediaDownloadedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(downloadMediaFile(with:fileType:config:progress:callback:));
// clang-format on

/// Query historical messages.
///
/// Available since: 2.0.0 and above.
/// Description: This method is used to query historical messages.
/// Use cases: When you need to obtain past historical messages, you can call this interface to query historical messages by paging.
/// When to call: Called when historical messages need to be queried.
/// Restrictions: Effective after login, invalid after logout. In the default room scenario (conversationType=1), offline message is disabled. If you need to enable it, please contact the corresponding technical support.
/// Related callbacks: [ZIMMessageQueriedCallback].
///
/// @param conversationID The session ID of the queried historical message.
/// @param conversationType conversation type.
/// @param config Query the configuration of historical messages.
/// @param callback Returns the result of querying historical messages.
- (void)queryHistoryMessageByConversationID:(NSString *)conversationID
                           conversationType:(ZIMConversationType)conversationType
                                     config:(ZIMMessageQueryConfig *)config
                                   callback:(ZIMMessageQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryHistoryMessage(by:conversationType:config:callback:));
// clang-format on

/// Query messages based on the message seq list.
///
/// Available since: 2.19.0 and above.
///
/// @param messageSeqs The list of message sequence numbers to query.
/// @param conversationID The session ID of the queried message.
/// @param conversationType conversation type.
/// @param callback The result callback for querying messages.
- (void)queryMessagesByMessageSeqs:(NSArray<NSNumber *> *)messageSeqs
                    conversationID:(NSString *)conversationID
                  conversationType:(ZIMConversationType)conversationType
                          callback:(ZIMMessageQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryMessages(by:conversationID:conversationType:callback:));
// clang-format on

/// delete message.
///
/// Available since: 2.0.0 and above.
/// Description: This method implements the function of deleting messages.
/// Use cases: The user needs to delete a message. When the user does not need to display a message, this method can be used to delete it.
/// When to call: Called when the message needs to be deleted.
/// Caution: The impact of deleting messages is limited to this account.
/// Restrictions: Effective after login.
/// Scope of impact: If the deleted message is the latest message of the session, the [conversationChanged] callback will be triggered, and if the message is unread, the [conversationTotalUnreadMessageCountUpdated] callback will be triggered.
/// Related callbacks: [ZIMMessageDeletedCallback]、[conversationChanged]、[conversationTotalUnreadMessageCountUpdated].
///
/// @param messageList List of deleted messages.
/// @param conversationID The session ID of the deleted message.
/// @param conversationType conversation type.
/// @param config Delete the configuration of the message.
/// @param callback Returns the result of deleting the message.
- (void)deleteMessages:(NSArray<ZIMMessage *> *)messageList
        conversationID:(NSString *)conversationID
      conversationType:(ZIMConversationType)conversationType
                config:(ZIMMessageDeleteConfig *)config
              callback:(ZIMMessageDeletedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(deleteMessages(_:conversationID:conversationType:config:callback:));
// clang-format on

/// Delete all message.
///
/// Available since: 2.0.0 and above.
/// Description: When you need to delete all messages under the target session, call this method.
/// Use cases: If you want to implement a group setting page to clear the chat information under the current session, you can call this interface.
/// When to call: The target session exists and the user is a member of this session.
/// Restrictions: Effective after login, invalid after logout.
/// Caution: The impact of deleting messages is limited to this account, and messages from other accounts will not be deleted.
/// Scope of impact: The [conversationChanged] callback is triggered, and if there are unread messages, the [conversationTotalUnreadMessageCountUpdated] callback is triggered.
/// Related callbacks: [ZIMMessageDeletedCallback].
///
/// @param conversationID The session ID of the message to be deleted.
/// @param conversationType conversation type.
/// @param config delete message configuration.
/// @param callback Returns the result of deleting a message by session ID.
- (void)deleteAllMessageByConversationID:(NSString *)conversationID
                        conversationType:(ZIMConversationType)conversationType
                                  config:(ZIMMessageDeleteConfig *)config
                                callback:(ZIMMessageDeletedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(deleteAllMessage(by:conversationType:config:callback:));
// clang-format on

/// Delete all messages for all conversations.
///
/// Available since: 2.14.0 and above.
/// Description: This method implements the function of deleting all messages for all sessions.
/// Use cases: The user needs to delete a message. When the user does not need to display a message, this method can be used to delete it.
/// When to call: Called when you need to delete all messages for all sessions.
/// Caution: IsAlsoDeleteServerMessage decided whether to delete a server message, the impact of deleting messages is limited to this account.
/// Restrictions: Effective after login.
/// Scope of impact: Call the interface trigger [zim:messageDeleted:] callback, if there are unread messages at this time, will trigger  [zim:conversationTotalUnreadMessageCountUpdated:] callback.
/// Related callbacks: [ZIMConversationMessagesAllDeletedCallback]、[zim:messageDeleted:]、[zim:conversationTotalUnreadMessageCountUpdated:].
///
/// @param config delete message configuration.
/// @param callback Returns the result of deleting all messages for all conversations.
- (void)deleteAllConversationMessagesWithConfig:(ZIMMessageDeleteConfig *)config
                                       callback:(ZIMConversationMessagesAllDeletedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(deleteAllConversationMessages(with:callback:));
// clang-format on

/// Insert a message to the local DB.
///
/// Available since: 2.4.0 and above.
/// Description: This method can insert a message directly to the local DB on the client side.
/// Use cases: The developer can combine the system message type, and convert the callback notification (for example, invite someone into the group, remove someone from the group, etc.) to the system message type on the client side and insert it into the local DB to achieve the effect of the system prompt .
/// When to call: It can be called after login.
/// Caution: Inserting "command" messages is not supported. To insert a "room" message, upgrade the SDK to 2.13.0 and above.
/// Related callbacks: [ZIMMessageInsertedCallback].
/// Related APIs: [queryHistoryMessageByConversationID:conversationType:config:callback:], [deleteAllMessageByConversationID:conversationType:config:callback:], [deleteMessages:conversationID:conversationType:config:callback:].
///
/// @param message The message to be sent.
/// @param conversationID Conversation ID.
/// @param conversationType Conversation type.
/// @param senderUserID The sender ID of this message.
/// @param callback The result callback of the inserted message.
- (void)insertMessageToLocalDB:(ZIMMessage *)message
                conversationID:(NSString *)conversationID
              conversationType:(ZIMConversationType)conversationType
                  senderUserID:(NSString *)senderUserID
                      callback:(ZIMMessageInsertedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(insertMessageToLocalDB(_:conversationID:conversationType:senderUserID:callback:));
// clang-format on

/// Set the receipt of a batch of messages to become read.
///
/// Available since: 2.5.0 and above.
/// Description: This method can set the receipt of a batch of messages to become read.
/// Use cases: Developers can use this method to set a batch of messages with receipts that have been read. If the sender is online, it will receive the [zim:messageReceiptChanged:] callback.
/// When to call: Callable after login. It is recommended to set the settings for the messages that need to be read on the message list page. It is not recommended to mix with [sendConversationMessageReceiptRead:conversationType:callback:].
/// Restrictions: Only support the settings for received messages with receipt status as PROCESSING.
/// Related callbacks: [ZIMMessageReceiptsReadSentCallback].
/// Related APIs: [sendMessage:toConversationID:conversationType:config:notification:callback:].
///
/// @param messageList The list of messages to be read with no more than 10 messages.
/// @param conversationID Conversation ID.
/// @param conversationType Conversation type.
/// @param callback Set the result callback of the read message.
- (void)sendMessageReceiptsRead:(NSArray<ZIMMessage *> *)messageList
                 conversationID:(NSString *)conversationID
               conversationType:(ZIMConversationType)conversationType
                       callback:(ZIMMessageReceiptsReadSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(sendMessageReceiptsRead(_:conversationID:conversationType:callback:));
// clang-format on

/// Query the receipt information of a batch of messages.
///
/// Available since: 2.5.0 and above.
/// Description: This method can query the receipt information of a batch of messages, including the status, the number of unread users and the number of read users.
/// Use cases: If you need to query the receipt status of the message, the number of unread users and the number of read users, you can call this interface.
/// When to call: Callable after login. If you need to query the detailed member list, you can query through the interface [queryGroupMessageReceiptReadMemberListByMessage:groupID:config:callback:] or [queryGroupMessageReceiptUnreadMemberListByMessage:groupID:config:callback:].
/// Restrictions: Only messages whose statuses are not NONE and UNKNOWN are supported.
/// Related callbacks: [ZIMMessageReceiptsInfoQueriedCallback].
/// Related APIs: [queryGroupMessageReceiptReadMemberListByMessage:groupID:config:callback:] , [queryGroupMessageReceiptUnreadMemberListByMessage:groupID:config:callback:].
///
/// @param messageList list of messages to query.
/// @param conversationID Conversation ID.
/// @param conversationType Conversation type.
/// @param callback Callback for the result of querying message receipt information.
- (void)queryMessageReceiptsInfoByMessageList:(NSArray<ZIMMessage *> *)messageList
                               conversationID:(NSString *)conversationID
                             conversationType:(ZIMConversationType)conversationType
                                     callback:(ZIMMessageReceiptsInfoQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryMessageReceiptsInfo(by:conversationID:conversationType:callback:));
// clang-format on

/// revoke message.
///
/// Available since: 2.5.0 and above.
/// Description: This method implements the function of message recall. The interface only allows recalling messages within 2 minutes. If you need to recall messages sent earlier, please contact technical support.
/// Use cases: The user needs to recall a message. This method can be used when the user does not want other users to see the message.
/// When to call: Called when the message needs to be revoked.
/// Caution: Room message revoke is not supported.
/// Restrictions: Login is required to use. To revoke messages from other members within the group, the group owner needs to use version 2.9.0 or above.
/// Related callbacks: If the revoked message is the latest message of the session, the [zim:conversationChanged:] callback will be triggered, and if the message is unread, the [zim:conversationTotalUnreadMessageCountUpdated:] callback will be triggered.
///
/// @param message The message needs to be revoke.
/// @param config Revoke the configuration of the message.
/// @param callback Returns the result of revoking the message.
- (void)revokeMessage:(ZIMMessage *)message
               config:(ZIMMessageRevokeConfig *)config
             callback:(ZIMMessageRevokedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(revokeMessage(_:config:callback:));
// clang-format on

/// Update the local expandable field of the message.
///
/// Available since: 2.2.0 or above.
/// Description: After the user logs in, calling this interface allows updating the local expandable field of the message.
/// When to call: After the user is logged in.
/// Privacy statement: Please avoid passing sensitive personal information, including but not limited to phone numbers, ID card numbers, passport numbers, real names, etc.
/// Related callbacks: [ ZIMMessageLocalExtendedDataUpdatedCallback ].
///
/// @param localExtendedData The expandable message field visible only on this end can store additional information locally and currently has a length limit of 128K. If you have special requirements, please contact ZEGO technical support for configuration.
/// @param message Message body to be updated
/// @param callback Callback function to modify local extension fields.
- (void)updateMessageLocalExtendedData:(NSString *)localExtendedData
                               message:(ZIMMessage *)message
                              callback:(ZIMMessageLocalExtendedDataUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateMessageLocalExtendedData(_:message:callback:));
// clang-format on

/// Edit message.
///
/// Available since: 2.20.0 and above.
/// Description: This method can be used to edit messages in single chat, group chat.
/// Use cases: When you need to edit message to the target user, target group chat after logging in, edit it through this interface.
/// Related callbacks: [ZIMMessageSendNotification *], [ZIMMessageEditedCallback], [zim:messageEdited:], [zim:conversationChanged:], [zim:messageRepliedInfoChanged:].
/// Related APIs: [queryHistoryMessageByConversationID:conversationType:config:callback:], [sendMessage:toConversationID:conversationType:config:notification:callback:].
///
/// @param message The message needs to be edited.
/// @param config Edit the configuration of the message.
/// @param notification Message send notification object (optional).
/// @param callback Returns the result of editing the message.
- (void)editMessage:(ZIMMessage *)message
             config:(ZIMMessageEditConfig *)config
       notification:(nullable ZIMMessageSendNotification *)notification
           callback:(ZIMMessageEditedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(editMessage(_:config:notification:callback:));
// clang-format on

/// Cancels sending of media message.
///
/// Available since: 2.22.0 and above.
/// Description: This method can be used to cancel the sending of a local media file upload message.
/// Related APIs: [queryHistoryMessageByConversationID:conversationType:config:callback:], [sendMessage:toConversationID:conversationType:config:notification:callback:].
///
/// @param message The message needs to be cancelled to be sent.
/// @param config The configuration of cancelling to be sent message.
/// @param callback Returns the result of cancelled the sending message.
- (void)cancelSendingMessage:(ZIMMessage *)message
                      config:(ZIMSendingMessageCancelConfig *)config
                    callback:(ZIMSendingMessageCancelledCallback)callback
    // clang-format off
    NS_SWIFT_NAME(cancelSendingMessage(_:config:callback:));
// clang-format on

/// Search local message list.
///
/// Available since: 2.9.0 and above.
/// Description: This method is used to search local messages.
/// Use cases: When it is necessary to search for past local messages based on keywords or other conditions, this interface can be called to perform pagination search for local messages.
/// Restrictions: Effective after login, invalid after logout. Searching is not supported in the room scene (conversationType=1).
/// Related callbacks: [ZIMMessagesSearchedCallback].
///
/// @param conversationID The conversation ID of the local message to be search.
/// @param conversationType conversation type.
/// @param config Search the configuration of local messages.
/// @param callback Callback of the search local message result.
- (void)searchLocalMessagesByConversationID:(NSString *)conversationID
                           conversationType:(ZIMConversationType)conversationType
                                     config:(ZIMMessageSearchConfig *)config
                                   callback:(ZIMMessagesSearchedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(searchLocalMessages(by:conversationType:config:callback:));
// clang-format on

/// Search global local message list.
///
/// Available since: 2.9.0 and above.
/// Description: This method is used to search global local messages.
/// Use cases: When there is a need to perform a global search of previous local messages based on keywords or other conditions, you can invoke this interface to search local messages by grouping them according to conversations.
/// Restrictions: Effective after login, invalid after logout. Searching global is not supported in the room scene (conversationType=1).
/// Related callbacks: [ZIMMessagesGlobalSearchedCallback].
///
/// @param config Search global the configuration of local messages.
/// @param callback Callback of the search global local message result.
- (void)searchGlobalLocalMessagesWithConfig:(ZIMMessageSearchConfig *)config
                                   callback:(ZIMMessagesGlobalSearchedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(searchGlobalLocalMessages(with:callback:));
// clang-format on

/// add message reaction
///
/// Available since: 2.10.0 and above.
/// Description: Message reaction refers to the user's response to a message. It can generally be used to add or remove emoticons for single chat or group chat messages, as well as to initiate group voting, confirm group results, and other operations.
/// Use cases: Users need to express their position on a certain message, such as liking, and this method can be used to express their position.
/// Caution: Room message reaction is not supported,and only messages sent within the last 7 days can be reacted to.
/// Restrictions: You can only use it after logging in. And only supports message reactions for single chat and group chat
/// Related callbacks: If the addition is successful, the [zim:messageReactionsChanged:] callback will be triggered. If the reaction is made to the latest message in the conversation, the [zim:conversationChanged:] callback will be triggered when the addition is successful.
///
/// @param reactionType Type of reaction, defined by you, with a maximum length of 32 bytes.
/// @param message The message needs reaction.
/// @param callback Returns the result of adding message reaction.
- (void)addMessageReaction:(NSString *)reactionType
                   message:(ZIMMessage *)message
                  callback:(ZIMMessageReactionAddedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(addMessageReaction(_:message:callback:));
// clang-format on

/// add message reaction
///
/// Available since: 2.28.0 and above.
/// Description: Message reaction refers to the user's response to a message. It can generally be used to add or remove emoticons for single chat or group chat messages, as well as to initiate group voting, confirm group results, and other operations.
/// Use cases: Users need to express their position on a certain message, such as liking, and this method can be used to express their position.
/// Caution: Room message reaction is not supported.
/// Restrictions: You can only use it after logging in. And only supports message reactions for single chat and group chat
/// Related callbacks: If the addition is successful, the [zim:messageReactionsChanged:] callback will be triggered. If the reaction is made to the latest message in the conversation, the [zim:conversationChanged:] callback will be triggered when the addition is successful.
///
/// @param reactionType Type of reaction, defined by you, with a maximum length of 32 bytes.
/// @param message The message needs reaction.
/// @param config Added configuration for reactions. It now supports reacting multiple times to the same item and increases the aggregated count accordingly.
/// @param callback Returns the result of adding message reaction.
- (void)addMessageReaction:(NSString *)reactionType
                   message:(ZIMMessage *)message
                    config:(nullable ZIMMessageReactionAddConfig *)config
                  callback:(ZIMMessageReactionAddedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(addMessageReaction(_:message:config:callback:));
// clang-format on

/// delete message reaction
///
/// Available since: 2.10.0 and above.
/// Description: Delete the reaction made by the local user.
/// Use cases: Users need to delete the status of a message that has already been stated, which can be done using this method.
/// Caution: Room message reaction is not supported.
/// Restrictions: You can only use it after logging in. And only supports message statements for single chat and group chat
/// Related callbacks: If the deletion is successful, the [zim:messageReactionsChanged:] callback will be triggered. If the reaction is deleted from the latest message in the conversation, the [zim:conversationChanged:] callback will be triggered when the addition is successful.
///
/// @param reactionType Reaction type. It must be the type of reaction made by the local user.
/// @param message The message needs reaction delete.
/// @param callback Returns the result of deleting reaction.
- (void)deleteMessageReaction:(NSString *)reactionType
                      message:(ZIMMessage *)message
                     callback:(ZIMMessageReactionDeletedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(deleteMessageReaction(_:message:callback:));
// clang-format on

/// Delete all of your reactions under this message
///
/// Available since: 2.28.0 and above.
/// Description: Delete all reactions made by the local user.
/// Use cases: Users need to delete the status of a message that has already been stated, which can be done using this method.
/// Caution: Room message reaction is not supported.
/// Restrictions: You can only use it after logging in. And only supports message statements for single chat and group chat
/// Related callbacks: If the deletion is successful, the [zim:messageReactionsChanged:] callback will be triggered. If the reaction is deleted from the latest message in the conversation, the [zim:conversationChanged:] callback will be triggered when the addition is successful.
///
/// @param message The message needs reaction delete.
/// @param callback Returns the result of deleting reaction.
- (void)deleteMessageAllReactionsByMessage:(ZIMMessage *)message
                                  callback:(ZIMMessageReactionsAllDeletedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(deleteMessageAllReactions(by:callback:));
// clang-format on

/// query message reaction userlist
///
/// Available since: 2.10.0 and above.
/// Description: This method is used to query specific user information under a certain state of a message.
/// Use cases: When it is necessary to obtain specific user information under a certain state of a message, this interface can be called to query state user messages in a paginated manner.
/// When to call: Call when you need to query reaction user information.
/// Restrictions: You can only use it after logging in. And only supports message statements for single chat and group chat
///
/// @param message The message needs querying reaction user list.
/// @param config reaction user query config.
/// @param callback the result of querying reaction user list.
- (void)queryMessageReactionUserListByMessage:(ZIMMessage *)message
                                       config:(ZIMMessageReactionUserQueryConfig *)config
                                     callback:(ZIMMessageReactionUserListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryMessageReactionUserList(by:config:callback:));
// clang-format on

/// query combine message detail
///
/// Available since: 2.14.0 and above.
/// Description: This method is used to query the sub-messages of the combine message.
/// Use cases: If you need to obtain the specific sub-messages under the combine message, you can call this API to query.
/// When to call: Call when you need to query the sub-messages of a combine message.
/// Restrictions: You can only use it after logging in.
///
/// @param message The combine message needs querying message list.
/// @param callback Callback for the result of querying combine message details.
- (void)queryCombineMessageDetailByMessage:(ZIMCombineMessage *)message
                                  callback:(ZIMCombineMessageDetailQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryCombineMessageDetail(by:callback:));
// clang-format on

/// send reply message.
///
/// Available since: 2.17.0 and above.
/// Description: This method can be used to send reply messages in single chat and group chat.
/// Use cases: When you need to send reply message to the target user and target group chat after logging in, send it through this interface.
/// When to call: It can be called after login.
/// Restrictions: The interval between sending messages should be greater than 100ms. Available after login, unavailable after logout.
/// Related callbacks: [zim:peerMessageReceived:info:fromUserID:], [zim:groupMessageReceived:info:fromGroupID:].
/// Related APIs: [queryHistoryMessageByConversationID:conversationType:config:callback:], [sendMessage:toConversationID:conversationType:config:notification:callback:], [sendMediaMessage].
///
/// @param message The message needs to be sent.
/// @param toOriginalMessage The message needs to be replied.
/// @param config The configuration of the message needs to be sent.
/// @param notification The notification of the message needs to be sent.
/// @param callback Returns the result of replying to the message.
- (void)replyMessage:(ZIMMessage *)message
    toOriginalMessage:(ZIMMessage *)toOriginalMessage
               config:(ZIMMessageSendConfig *)config
         notification:(nullable ZIMMessageSendNotification *)notification
             callback:(ZIMMessageSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(replyMessage(_:toOriginalMessage:config:notification:callback:));
// clang-format on

/// Query message replied list.
///
/// Available since: 2.17.0 and above.
/// Description: Query the reply message list.
/// Use cases: Developers can use this method to query the entire reply message tree.
/// When to call: Callable after login.
///
/// @param message The message needs to be queried replied list.
/// @param config The configuration of the message needs to be queried replied list.
/// @param callback Returns the result of querying replied list.
- (void)queryMessageRepliedListByMessage:(ZIMMessage *)message
                                  config:(ZIMMessageRepliedListQueryConfig *)config
                                callback:(ZIMMessageRepliedListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryMessageRepliedList(by:config:callback:));
// clang-format on

/// Pin or unpin message.
///
/// Available since: 2.25.0 and above.
/// Description: This method can be used to pin or unpin successfully sent messages in single chats or group chats.
/// Use cases: After logging in, when you need to pin or unpin a successfully sent message to a target user or target group chat, perform the operation via this interface.
/// Related callbacks: [ZIMMessagePinnedCallback], [zim:messagePinStatusChanged:].
/// Related APIs: [queryPinnedMessageListByConversationID:conversationType:callback:], [sendMessage:toConversationID:conversationType:config:notification:callback:].
///
/// @param message The message needs to be pinned.
/// @param isPinned Whether to pin.
/// @param callback Returns the result of pinning message.
- (void)pinMessage:(ZIMMessage *)message
          isPinned:(BOOL)isPinned
          callback:(ZIMMessagePinnedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(pinMessage(_:isPinned:callback:));
// clang-format on

/// Pin message.
///
/// Use cases: After logging in, when you need to pin or unpin a successfully sent message for a target user or target group chat, use this API to perform the operation.
/// Related callbacks: ZIMMessagePinnedCallback, onMessagePinStatusChanged.
/// Related APIs: queryPinnedMessageList, sendMessage.
///
/// @param message The message needs to be pinned.
/// @param isPinned Whether to pin.
/// @param config Pinning configuration parameters.
/// @param callback Returns the result of pinning message.
- (void)pinMessage:(ZIMMessage *)message
          isPinned:(BOOL)isPinned
            config:(nullable ZIMMessagePinConfig *)config
          callback:(ZIMMessagePinnedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(pinMessage(_:isPinned:config:callback:));
// clang-format on

/// Query pinned message list.
///
/// Available since: 2.25.0 and above.
/// Description: This method is used to query the list of pinned messages.
/// Use cases: When you need to display pinned messages, you can call this interface to query the list of pinned messages within a conversation.
/// When to call: Called when pinned messages need to be queried.
/// Restrictions: The SDK must be logged in and the message pinning feature must be supported to use this interface.
/// Related callbacks: [ZIMPinnedMessageListQueriedCallback].
///
/// @param conversationID Conversation ID.
/// @param conversationType Conversation type.
/// @param callback Returns the result of querying pinned message list.
- (void)queryPinnedMessageListByConversationID:(NSString *)conversationID
                              conversationType:(ZIMConversationType)conversationType
                                      callback:(ZIMPinnedMessageListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryPinnedMessageList(by:conversationType:callback:));
// clang-format on

/// Query the local message cache of the current user.
///
/// Available since: 2.15.0 and above.
/// Description: Query the local message cache of the current user.
/// Use cases: This interface is invoked when the local message cache needs to be queried.
/// Restrictions: This takes effect after the login and becomes invalid after the logout.
/// Related callbacks: [ZIMFileCacheQueriedCallback].
///
/// @param config Query the cache configuration.
/// @param callback Return the result of the query cache.
- (void)queryLocalFileCacheWithConfig:(ZIMFileCacheQueryConfig *)config
                             callback:(ZIMFileCacheQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryLocalFileCache(with:callback:));
// clang-format on

/// Clear the local message cache of the current user.
///
/// Available since: 2.15.0 and above.
/// Description: Clear the local message cache of the current user.
/// Use cases: This interface is invoked when the local message cache needs to be cleared.
/// Restrictions: This takes effect after the login and becomes invalid after the logout.
/// Related callbacks: [ZIMFileCacheClearedCallback].
///
/// @param config Clear the cache configuration.
/// @param callback Return the result of clearing the cache.
- (void)clearLocalFileCacheWithConfig:(ZIMFileCacheClearConfig *)config
                             callback:(ZIMFileCacheClearedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(clearLocalFileCache(with:callback:));
// clang-format on

/// Create and join a room.
///
/// Available since: 1.1.0 or above.
/// Description: Users can create and join rooms through this api, other users can join this room through [joinRoom:callback:] function.
/// Use cases: When you need to create a multi-person chat scene, you can create and join a room by this API.
/// When to call: It can be called after creating a ZIM instance through [createWithAppConfig:].
/// Caution: When everyone leaves the room, the room will be automatically destroyed.
/// Restrictions: If the room already exists, an error will occur when calling this API. For details, please refer to the returned error code handling.
/// Related callbacks: The result of the room creation can be obtained through the [ZIMRoomCreatedCallback] callback.
/// Related APIs: You can join the room through [joinRoom:callback:] and leave the room with [leaveRoom:callback:].
///
/// @param roomInfo The configuration information of the room to be created.
/// @param callback Callback of the result of creating the room.
- (void)createRoom:(ZIMRoomInfo *)roomInfo
          callback:(ZIMRoomCreatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(createRoom(with:callback:));
// clang-format on

/// Create a room with advanced settings
///
/// Available since: 1.3.0.
/// Description: Users can create and join rooms through this api, other users can join this room through [joinRoom:callback:] function.
/// Use cases: When you need to create a multi-person chat scenario with custom attributes, use this API to create and join a room.
/// When to call: Can be called after login.
/// Caution: After all users leave the room, it will be automatically destroyed. A user can be in at most 5 rooms at the same time.
/// Restrictions: If the room already exists, calling this API will result in an error. Please refer to the returned error code for handling.
/// Related callbacks: The result of creating a room can be obtained through the [onRoomCreated] callback.
/// Related APIs: Use [joinRoom:callback:] to join a room, and [leaveRoom:callback:] to leave a room.
///
/// @param roomInfo The configuration information of the room to be created.
/// @param config The advanced properties of the room to be created.
/// @param callback Callback of the result of creating the room.
- (void)createRoom:(ZIMRoomInfo *)roomInfo
            config:(nullable ZIMRoomAdvancedConfig *)config
          callback:(ZIMRoomCreatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(createRoom(with:config:callback:));
// clang-format on

/// Join a room.
///
/// Available since: 1.1.0 or above.
/// Description: If the room does not exist, the join fails and you need to call [createRoom:callback:] to create the room first.
/// Use cases: In a multi-person chat scenario, users can call this interface to enter the room when they need to join the room.
/// When to call: It can be called after creating a ZIM instance through [createWithAppConfig:].
/// Caution: When everyone leaves the room, the room will be automatically destroyed.
/// Related callbacks: The result of joining the room can be obtained through the [ZIMRoomJoinedCallback] callback.
/// Related APIs: You can create a room with [createRoom:callback:] and leave the room with [leaveRoom:callback:].
///
/// @param roomID ID of the room to join.
/// @param callback Callback of the result of joining the room.
- (void)joinRoom:(NSString *)roomID
        callback:(ZIMRoomJoinedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(joinRoom(by:callback:));
// clang-format on

/// Enter the room. If the room does not exist, it will be created automatically.
///
/// Available since: 2.1.0.
/// Description: After calling this API, If the room already exists, join the room directly; if the room does not exist, create a room and join. At the same time, if the room does not exist, after calling this interface, the room advanced properties set by the user will take effect.
/// Use cases: When you need to enter a multi-person chat scene with custom attributes, and you do not need to distinguish whether the room is created or added, you can enter a room through this interface.
/// When to call: It can be called after logging in.
/// Caution: When everyone leaves the room, the room will be automatically destroyed, and a user can be in a maximum of 5 rooms at the same time. [enterRoom:config:callback:] is equivalent to [createRoom:callback:] and [joinRoom:callback:], so you only need to choose one of the APIs.
/// Related callbacks: The result of entering the room can be obtained through the [ZIMRoomEnteredCallback] callback.
/// Related APIs: You can enter the room through [enterRoom:config:callback:], and leave the room through [leaveRoom:callback:].
///
/// @param roomInfo Configuration information for the room that will be created. Only the first user who enters the room creates roomName and takes effect.
/// @param config Advanced properties of the room that will be created. Only the first user who enters the room is configured to take effect.
/// @param callback Callback of the result of entering the room.
- (void)enterRoom:(ZIMRoomInfo *)roomInfo
           config:(nullable ZIMRoomAdvancedConfig *)config
         callback:(ZIMRoomEnteredCallback)callback
    // clang-format off
    NS_SWIFT_NAME(enterRoom(with:config:callback:));
// clang-format on

/// Switch from one room to another. If the room does not exist, it will decide whether to create the corresponding room based on the passed parameters.
///
/// Available since: 2.18.0.
/// Description: After calling this API, If the room already exists, join the room directly; if the room does not exist, create a room and join. At the same time, if the room does not exist, after calling this interface, the room advanced properties set by the user will take effect.
/// Use cases: Scenarios that require quick switching from one room to another.
/// When to call: It can be called after logging in.
/// Related callbacks: The result of switching the room can be obtained through the [ZIMRoomSwitchedCallback] callback.
///
/// @param fromRoomID ID of the source room to switch.
/// @param toRoomInfo Configuration information for the room to switch to.
/// @param isCreateWhenRoomNotExisted Whether to create the room if it does not exist.
/// @param config Advanced properties for the room to switch to.
/// @param callback Callback of the result of switching the room.
- (void)switchRoomFromRoomID:(NSString *)fromRoomID
                    toRoomInfo:(ZIMRoomInfo *)toRoomInfo
    isCreateWhenRoomNotExisted:(BOOL)isCreateWhenRoomNotExisted
                        config:(nullable ZIMRoomAdvancedConfig *)config
                      callback:(ZIMRoomSwitchedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(switchRoom(from:toRoomInfo:isCreateWhenRoomNotExisted:config:callback:));
// clang-format on

/// Leave a room.
///
/// Available since: 1.1.0 or above.
/// Description: When the user in the room needs to leave the room, use [leaveRoom:callback:] to leave the room. If the room does not exist, the leave fails.
/// Use cases: In the multi-person chat scenario, when users in the room need to leave the room, they can leave the room through this interface.
/// When to call: After creating a ZIM instance via [createWithAppConfig:], it can be called when the user is in the room.
/// Caution: If the current user is not in this room, the exit fails. When everyone leaves the room, the room will be automatically destroyed.
/// Related callbacks: The result of leaving the room can be obtained through the [ZIMRoomLeftCallback] callback.
/// Related APIs: You can create a room through [createRoom:callback:] and join a room with [joinRoom:callback:].
///
/// @param roomID ID of the room to leave.
/// @param callback Callback of the result of leave the room.
- (void)leaveRoom:(NSString *)roomID
         callback:(ZIMRoomLeftCallback)callback
    // clang-format off
    NS_SWIFT_NAME(leaveRoom(by:callback:));
// clang-format on

/// Leave all rooms entered.
///
/// Available since: 2.15.0 or above.
/// Description: Call this interface to exit all rooms you have entered at once.
/// When to call: After creating a ZIM instance via [createWithAppConfig:], it can be called when the user is in the room.
/// Caution: If the current user is not in this room, leaving will fail; and calling this interface can only leave the room entered under the current terminal, and will not affect the rooms entered by other terminals with multi-terminal login.
/// Related callbacks: The result of leaving the room can be obtained through the [ZIMRoomAllLeftCallback] callback.
///
/// @param callback Callback of the result of leave the room.
- (void)leaveAllRoom:(ZIMRoomAllLeftCallback)callback
    // clang-format off
    NS_SWIFT_NAME(leaveAllRoom(_:));
// clang-format on

/// Query the list of members in the room.
///
/// Available since: 1.1.0 or above.
/// Description: After joining a room, you can use this function to get the list of members in the room.
/// Use cases: When a developer needs to obtain a list of room members for other business operations, this interface can be called to obtain a list of members.
/// When to call: After creating a ZIM instance through [createWithAppConfig:], and the user is in the room that needs to be queried, you can call this interface.
/// Caution: To use this feature, please contact ZEGOCLOUD technical support. If the user is not currently in this room, the query fails. When there are more than 500 room members, the result of querying the list of room members can only contain the information of a maximum of 500 members.
/// Related callbacks: Through the [ZIMRoomMemberQueriedCallback] callback, you can get the result of querying the room member list.
/// Related APIs: You can check the online number of people in the room through [queryRoomOnlineMemberCountByRoomID:callback:].
///
/// @param roomID ID of the room to query.
/// @param config Configuration of query room member operation.
/// @param callback Callback for the result of querying room members list.
- (void)queryRoomMemberListByRoomID:(NSString *)roomID
                             config:(ZIMRoomMemberQueryConfig *)config
                           callback:(ZIMRoomMemberQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryRoomMemberList(by:config:callback:));
// clang-format on

/// Query the information of the specified userID in the specified room.
///
/// Available since: 2.8.0 and above.
/// Description: This method can query the information of up to ten users in the specified room of the logged-in user.
/// Use cases: When you need to know the user information in the specified room, you can call this interface to obtain the data source.
/// When to call: Can be invoked after login.
/// Restrictions: Available after login, unavailable after logout, up to ten users can be queried at one time.
///
/// @param userIDs List of user IDs to query.
/// @param roomID The room ID of the specified room.
/// @param callback Callback for querying room user information.
- (void)queryRoomMembersByUserIDs:(NSArray<NSString *> *)userIDs
                           roomID:(NSString *)roomID
                         callback:(ZIMRoomMembersQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryRoomMembers(by:roomID:callback:));
// clang-format on

/// Query the number of online members in the room.
///
/// Available since: 1.1.0 or above.
/// Description: After joining a room, you can use this function to get the number of online members in the room.
/// Use cases: When a developer needs to obtain the number of room members who are online, this interface can be called.
/// When to call: After creating a ZIM instance through [createWithAppConfig:], and the user is in the room that needs to be queried, this interface can be called.
/// Caution: If the user is not currently in this room, the query will fail.
/// Related callbacks: The result of querying the online number of room members can be obtained through the [ZIMRoomOnlineMemberCountQueriedCallback] callback.
/// Related APIs: the room member can be inquired through [queryRoomMemberListByRoomID:config:callback:].
///
/// @param roomID ID of the room to query.
/// @param callback Callback for the result of querying room online members count.
- (void)queryRoomOnlineMemberCountByRoomID:(NSString *)roomID
                                  callback:(ZIMRoomOnlineMemberCountQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryRoomOnlineMemberCount(by:callback:));
// clang-format on

/// Set room attributes (use this for all additions and changes).
///
/// Available since: 1.3.0.
/// Description: Used to set room properties.
/// Use cases: This interface is used when you need to set the mic bit in a chat room.
/// When to call: after login, and in the relevant room to call.
/// Restrictions: You can set a maximum of 20 properties per room.
/// Caution: Key-value of the room property. The default key length is 16 and the default value length is 1024.
/// Default value: [ZIMRoomAttributesSetConfig *] the space-time of the default configuration is optional, and do not update the owner, and involves the room properties in the owner is not automatically deleted after exit.
/// Privacy statement: Try not to introduce sensitive information related to personal privacy into the property of the room, including but not limited to mobile phone number, ID number, passport number, real name, etc.
/// Related callbacks: [ZIMRoomAttributesOperatedCallback].
/// Related APIs: [deleteRoomAttributesByKeys:roomID:config:callback:] to delete room attributes. [queryRoomAllAttributesByRoomID:callback:], queries the room attributes.
///
/// @param roomAttributes Room attributes to be set.
/// @param roomID To modify the room number of the room attribute.
/// @param config Behavior configuration of the operation.
/// @param callback Operation callback for setting room properties.
- (void)setRoomAttributes:(NSDictionary<NSString *, NSString *> *)roomAttributes
                   roomID:(NSString *)roomID
                   config:(nullable ZIMRoomAttributesSetConfig *)config
                 callback:(ZIMRoomAttributesOperatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(setRoomAttributes(_:roomID:config:callback:));
// clang-format on

/// Delete room attributes.
///
/// Available since: 1.3.0.
/// Use cases: This interface can be used when a voice chat room needs to delete a seat.
/// When to call: After login and while in the relevant room.
/// Default value: The default configuration when [ZIMRoomAttributesDeleteConfig *] is empty is non-forced operation.
/// Scope of impact: Deletes the room attributes of the existing room.
/// Related callbacks: [ZIMRoomAttributesOperatedCallback].
/// Related APIs: [setRoomAttributes:roomID:config:callback:] to set room attributes. [queryRoomAllAttributesByRoomID:callback:] to query room attributes.
/// Description: Used to delete room attributes.
///
/// @param keys The key of the room attribute to be deleted.
/// @param roomID To modify the room number of the room attribute
/// @param config Behavior configuration of the operation.
/// @param callback Operation callback for setting room properties.
- (void)deleteRoomAttributesByKeys:(NSArray<NSString *> *)keys
                            roomID:(NSString *)roomID
                            config:(nullable ZIMRoomAttributesDeleteConfig *)config
                          callback:(ZIMRoomAttributesOperatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(deleteRoomAttributes(by:roomID:config:callback:));
// clang-format on

/// Open combination room attribute operation.
///
/// Available since: 1.3.0.
/// Use cases: When a voice chat room needs to switch seats, this interface can be used to initiate a batch operation.
/// When to call: After login and while in the relevant room.
/// Caution: After starting batch operations on room attributes, all set and delete operations will be included in the batch until the batch operation is complete. Consecutive calls reset the state. Not calling [endRoomAttributesBatchOperationWithRoomID:callback:] is treated as no operation.
/// Scope of impact: After being enabled, set and delete room attribute operations will be included in this batch operation.
/// Related APIs: [endRoomAttributesBatchOperationWithRoomID:callback:] to complete the batch operation.
/// Description: Used to turn on the combination of room attributes.
///
/// @param roomID The number of the room where the combined operation needs to be turned on.
/// @param config The configuration of the combined operation.
- (void)beginRoomAttributesBatchOperationWithRoomID:(NSString *)roomID
                                             config:
                                                 (nullable ZIMRoomAttributesBatchOperationConfig *)
                                                     config
    // clang-format off
    NS_SWIFT_NAME(beginRoomAttributesBatchOperation(with:config:));
// clang-format on

/// Complete the property operation of the combined room.
///
/// Available since: 1.3.0.
/// Description: After completing the operation of combining room attributes, all the setting/deleting operations from the last call to beginRoomAttributesBatchOperation to this operation will be completed for the room.
/// Use cases: This interface can be used when a voice chat room needs to switch seats.
/// When to call: After login, execute after [beginRoomAttributesBatchOperationWithRoomID:config:].
/// Restrictions: Requires that batch operations have been started in the room.
/// Caution: Calling without [beginRoomAttributesBatchOperationWithRoomID:config:] will return an error. Not calling [endRoomAttributesBatchOperationWithRoomID:callback:] after [beginRoomAttributesBatchOperationWithRoomID:config:] is treated as no operation.
/// Scope of impact: Set and delete room attributes within the same room.
/// Related callbacks: [ZIMRoomAttributesBatchOperatedCallback].
/// Related APIs: [beginRoomAttributesBatchOperationWithRoomID:config:] to start the batch operation.
///
/// @param roomID To modify the room number of the room attribute.
/// @param callback Callback for combined operation.
- (void)endRoomAttributesBatchOperationWithRoomID:(NSString *)roomID
                                         callback:(ZIMRoomAttributesBatchOperatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(endRoomAttributesBatchOperation(with:callback:));
// clang-format on

/// Query all properties of the room.
///
/// Available since: 1.3.0.
/// When to call: After login and while in the relevant room.
/// Use cases: This interface can be used when a voice chat room needs to query seat information.
/// Related callbacks: [ZIMRoomAttributesQueriedCallback].
/// Related APIs: [deleteRoomAttributesByKeys:roomID:config:callback:] to delete room attributes. [setRoomAttributes:roomID:config:callback:] to set room attributes.
/// Description: Used to query room attributes.
///
/// @param roomID Need to query the room number of the custom attributes.
/// @param callback Callback for querying room attributes.
- (void)queryRoomAllAttributesByRoomID:(NSString *)roomID
                              callback:(ZIMRoomAttributesQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryRoomAllAttributes(by:callback:));
// clang-format on

/// Set room member attributes (use this for all additions and changes).
///
/// Available since: 2.4.0 and above.
/// Description: Call this API to set room user properties of members in the room.
/// Use cases: If you need to set a level for members in the room, you can use this interface to set a state.
/// Default value: [ZIMRoomMemberAttributesSetConfig *] Default constructor isDeleteAfterOwnerLeft is true.
/// When to call: After logging in and calling in the relevant room.
/// Restrictions: A maximum of 500 user attributes can be set in each room and stored in the key-value mode. If you need to increase the attribute limit, please contact ZEGO technical support. The total length of user attribute key-values owned by each user in a room cannot exceed 144 bytes, and the number of key-values cannot exceed 30 pairs. The length of a single key-value cannot exceed 8 bytes for a Key and 64 bytes for a Value. If you need to raise the cap, please contact ZEGO technical support. After the room is destroyed, the user-defined user properties are also destroyed.
/// Related callbacks: [ZIMRoomMembersAttributesOperatedCallback],[zim:roomMemberAttributesUpdated:operatedInfo:roomID:].
/// Related APIs: [queryRoomMembersAttributesByUserIDs:roomID:callback:], [queryRoomMemberAttributesListByRoomID:config:callback:].
///
/// @param attributes Room member attributes to be set.
/// @param userIDs A list of userIDs to set.
/// @param roomID Room ID.
/// @param config Behavior configuration of the operation.
/// @param callback Action callback for setting room members attributes.
- (void)setRoomMembersAttributes:(NSDictionary<NSString *, NSString *> *)attributes
                         userIDs:(NSArray<NSString *> *)userIDs
                          roomID:(NSString *)roomID
                          config:(ZIMRoomMemberAttributesSetConfig *)config
                        callback:(ZIMRoomMembersAttributesOperatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(setRoomMembersAttributes(_:userIDs:roomID:config:callback:));
// clang-format on

/// Batch query the room user attributes of the members in the room.
///
/// Available since: 2.4.0 or later.
/// Description: Call this API to batch query the room user attributes of the members in the room.
/// Use cases: Use this interface when you need to specify that you want to query some room users.
/// Restrictions: The maximum call frequency is 5 times within 30 seconds by default, and the maximum query time is 100 people.
/// Related callbacks: [ZIMRoomMembersAttributesQueriedCallback].
/// Related APIs: [setRoomMembersAttributes:userIDs:roomID:config:callback:]、[queryRoomMemberAttributesListByRoomID:config:callback:].
/// Life cycle: It is available after logging in and joining the corresponding room, but unavailable after leaving the corresponding room.
///
/// @param userIDs A list of userIDs to query.
/// @param roomID Room ID.
/// @param callback Callback for the result of batch query of room user attributes.
- (void)queryRoomMembersAttributesByUserIDs:(NSArray<NSString *> *)userIDs
                                     roomID:(NSString *)roomID
                                   callback:(ZIMRoomMembersAttributesQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryRoomMembersAttributes(by:roomID:callback:));
// clang-format on

/// paginate the room user properties that have room property members in the room.
///
/// Available since: 2.4.0 or later.
/// Description: paginate the room user properties that have room property members in the room.
/// Use cases: This interface is used when you need to query all room users.
/// Restrictions: The maximum call frequency is 5 times within 30 seconds by default, and the maximum query time is 100 people.
/// Related callbacks: [ZIMRoomMemberAttributesListQueriedCallback].
/// Related APIs: [setRoomMembersAttributes:userIDs:roomID:config:callback:]、[queryRoomMembersAttributesByUserIDs:roomID:callback:].
/// Life cycle: It is available after logging in and joining the corresponding room, but unavailable after leaving the corresponding room.
///
/// @param roomID Room ID.
/// @param config Behavior configuration of the operation.
/// @param callback Result callback for querying member attributes in the room.
- (void)queryRoomMemberAttributesListByRoomID:(NSString *)roomID
                                       config:(ZIMRoomMemberAttributesQueryConfig *)config
                                     callback:(ZIMRoomMemberAttributesListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryRoomMemberAttributesList(by:config:callback:));
// clang-format on

/// Create groups.
///
/// Available since: 2.0.0 and above.
/// Description: You can call this interface to create a group, and the person who calls this interface is the group leader. An empty string if the group name is left blank.
/// Use cases: You can use this interface to create a chat scenario and join a group.
/// When to call: After you create a ZIM instance with [createWithAppConfig:] and login with [loginWithUserID:config:callback:].
/// Restrictions: Available after login, unavailable after logout. UserIDs support a maximum of 100 users. It is not possible to use a previously used groupID to create a group again, regardless of whether the previous group has been dismissed.
/// Scope of impact: You can use [joinGroup:callback:] to join a group, [leaveGroup:callback:] to leave a group, or [dismissGroup:callback:] to dismiss a group.
/// Related callbacks: The result of creating the group is obtained through the [ZIMGroupCreatedCallback] callback.
/// Related APIs: Call [joinGroup:callback:] to join a group, call [leaveGroup:callback:] to leave a group, call [dismissGroup:callback:] to dismiss a group.
///
/// @param groupInfo Basic information of the group to be created.
/// @param userIDs Configuration information for the group to be created.
/// @param callback Callback for the result of creating a group.
- (void)createGroup:(ZIMGroupInfo *)groupInfo
            userIDs:(NSArray<NSString *> *)userIDs
           callback:(ZIMGroupCreatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(createGroup(with:userIDs:callback:));
// clang-format on

/// Create a group with the andvanced info such as group attributes and group notice.
///
/// Available since: 2.0.0 and above.
/// Description: You can call this interface to create a group, and the person who calls this interface is the group leader.
/// Use cases: You can use this interface to create a chat scenario and join a group.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Caution: Available after login, unavailable after logout. UserIDs can have a maximum of 100 users and a group can have a maximum of 500 users.
/// Related callbacks: The result of creating the group is obtained through the [ZIMGroupCreatedCallback] callback.
/// Related APIs: You can use [joinGroup:callback:] to join a group, [leaveGroup:callback:] to leave a group, or [dismissGroup:callback:] to dismiss a group.
///
/// @param groupInfo Configuration information for the group to be created.
/// @param userIDs List of users invited to the group.
/// @param config Create the relevant configuration of the group.
/// @param callback Callback for the result of creating a group.
- (void)createGroup:(ZIMGroupInfo *)groupInfo
            userIDs:(NSArray<NSString *> *)userIDs
             config:(nullable ZIMGroupAdvancedConfig *)config
           callback:(ZIMGroupCreatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(createGroup(with:userIDs:config:callback:));
// clang-format on

/// Dismiss the group.
///
/// Available since: 2.0.0 and above.
/// Description: When a group is created, you can use [dismissGroup:callback:] to dismiss it.
/// Use cases: After you create a chat group, you do not need to use this interface to dissolve the group.
/// When to call: This parameter can be called after a group is created by using [createGroup:userIDs:callback:].
/// Caution: A non-group owner cannot dissolve a group.
/// Related callbacks: Through callback can get [ZIMGroupDismissedCallback] dissolution results of the room, through [zim:groupStateChanged:event:operatedInfo:groupInfo:] listen callback can get the room status.
/// Related APIs: You can use [createGroup:userIDs:callback:] to create a group, [joinGroup:callback:] to join a group, and [leaveGroup:callback:] to leave a group.
///
/// @param groupID The ID of the group to be dismissed.
/// @param callback Callback for the result of dismissing the group.
- (void)dismissGroup:(NSString *)groupID
            callback:(ZIMGroupDismissedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(dismissGroup(by:callback:));
// clang-format on

/// Join a group.
///
/// Available since: 2.0.0 and above.
/// Description: After a group is created, other users can use [joinGroup:callback:] to join the group.
/// Use cases: This interface is used to join a group in a chat scenario.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Caution: Available after login, unavailable after logout. If you have joined a group, the join succeeds. A group is limited to 500 people and fails to join when it is full.
/// Related callbacks: To get the result of joining the room, call [ZIMGroupJoinedCallback].
/// Related APIs: You can use [createGroup:userIDs:callback:] to create a group, [leaveGroup:callback:] to leave a group, or [dismissGroup:callback:] to dismiss a group.
///
/// @param groupID The group ID to join.
/// @param callback Callback for the result of joining the group.
- (void)joinGroup:(NSString *)groupID
         callback:(ZIMGroupJoinedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(joinGroup(by:callback:));
// clang-format on

/// Leave the group.
///
/// Available since: 2.0.0 and above.
/// Description: After a user joins a group, the user can leave the group through this interface.
/// Use cases: This interface is used to exit a chat group.
/// When to call: It can be invoked after a ZIM instance is created through [createWithAppConfig:] and logged in.
/// Restrictions: Available after login, unavailable after logout.
/// Caution: When the group owner quits the group, the identity of the group owner will be automatically transferred to the earliest member who joined the group. When all members exit the group, the group is automatically dissolved.
/// Scope of impact: You can use [createGroup:userIDs:callback:] to create a group, [joinGroup:callback:] to join a group, or [dismissGroup:callback:] to dismiss a group.
/// Related callbacks: The result of leaving the room can be obtained by the [ZIMGroupLeftCallback] callback.
///
/// @param groupID The group ID to leave.
/// @param callback Callback for the result of leaving the group.
- (void)leaveGroup:(NSString *)groupID
          callback:(ZIMGroupLeftCallback)callback
    // clang-format off
    NS_SWIFT_NAME(leaveGroup(by:callback:));
// clang-format on

/// invite some members into the group.
///
/// Available since: 2.0.0 and above.
/// Description: After a group is created, users can add multiple users to the group through this interface. The interface can be invoked by both the master and members of the group.
/// Use cases: This interface allows you to invite others to join a group chat.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: The maximum number of userIDs users can join the group is 100. If the number of users reaches 100, the interface callback will notify the user. The maximum number of people in a group is 500.
/// Caution: This interface does not require the peer's consent or the peer's online status. The service layer determines the number of invited users.
/// Related callbacks: Through the callback [ZIMGroupUsersInvitedCallback] can add multiple users into the group's results.
/// Related APIs: KickGroupMember can be used to kick a target user out of the group.
///
/// @param userIDs The list of user IDs to invite into the group.
/// @param groupID The target group ID.
/// @param callback Callback for the result of inviting users into the group.
- (void)inviteUsersIntoGroup:(NSArray<NSString *> *)userIDs
                     groupID:(NSString *)groupID
                    callback:(ZIMGroupUsersInvitedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(inviteUsersIntoGroup(with:groupID:callback:));
// clang-format on

/// kick some members out of the group.
///
/// Available since: 2.0.0 and above.
/// Description: After a user joins a group, you can use this method to remove the user from the group.
/// Use cases: You can use this method to remove one or more users from the group.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: You can't kick someone unless you're the leader of the group.
/// Caution: This interface does not require the peer's consent or the peer's online status. It cannot accept group-related callbacks after being kicked out. History messages and sessions remain after being kicked out and can still enter the group.
/// Related callbacks: Through the callback [ZIMGroupMemberKickedCallback] can get the user kicked out the results of the group.
/// Related APIs: You can invite a target user into a group through [inviteUsersIntoGroup:groupID:callback:].
///
/// @param userIDs The list of user IDs to kick out of the group.
/// @param groupID The target group ID.
/// @param callback Callback for the result of kicking members out of the group.
- (void)kickGroupMembers:(NSArray<NSString *> *)userIDs
                 groupID:(NSString *)groupID
                callback:(ZIMGroupMemberKickedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(kickGroupMembers(by:groupID:callback:));
// clang-format on

/// Transfer the group owner.
///
/// Available since: 2.0.0 and above.
/// Description: After a group is created, the group owner can use this method to assign the group owner to a specified user.
/// Use cases: In a group chat scenario, you can transfer the group master through this interface.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: You cannot transfer a group owner if you are not a group owner.
/// Related callbacks: Through the callback [ZIMGroupOwnerTransferredCallback] can get the result of the transfer of the group manager.
///
/// @param toUserID The user ID of the new group owner.
/// @param groupID The target group ID.
/// @param callback Callback for the result of transferring the group owner.
- (void)transferGroupOwnerToUserID:(NSString *)toUserID
                           groupID:(NSString *)groupID
                          callback:(ZIMGroupOwnerTransferredCallback)callback
    // clang-format off
    NS_SWIFT_NAME(transferGroupOwner(to:groupID:callback:));
// clang-format on

/// Query group information.
///
/// Available since: 2.0.0 and above.
/// Description: Query information about a created group.
/// Use cases: You need to obtain group information for display.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: Available after login, unavailable after logout.
/// Related callbacks: Through the callback [ZIMGroupInfoQueriedCallback] can query the result of the group information.
///
/// @param groupID The group ID of the group information to be queried.
/// @param callback Callback for the result of querying group information.
- (void)queryGroupInfoByGroupID:(NSString *)groupID
                       callback:(ZIMGroupInfoQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryGroupInfo(by:callback:));
// clang-format on

/// Query group member information.
///
/// Available since: 2.0.0 and above.
/// Description: After a group is created, you can use this method to query information about a specified group member.
/// Use cases: You need to obtain the specified group member information for display or interaction.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: Available after login, unavailable after logout.
/// Related callbacks: Through the callback [ZIMGroupMemberInfoQueriedCallback] can get the query specifies the result of group membership information.
///
/// @param userID User ID of the queried member information.
/// @param groupID The ID of the group whose member information will be queried.
/// @param callback Callback for the result of querying group member information.
- (void)queryGroupMemberInfoByUserID:(NSString *)userID
                             groupID:(NSString *)groupID
                            callback:(ZIMGroupMemberInfoQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryGroupMemberInfo(by:groupID:callback:));
// clang-format on

/// Query the group list.
///
/// Available since: 2.0.0 and above.
/// Description: Query the list of all groups.
/// Use cases: You need to get a list of groups to display.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: Available after login, unavailable after logout.
/// Related callbacks: Through the callback [ZIMGroupListQueriedCallback] can get a check list of all current group results.
///
/// @param callback Callback for querying the result of the group list.
- (void)queryGroupList:(ZIMGroupListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryGroupList(_:));
// clang-format on

/// Query the group list.
///
/// Available since: 2.27.0 and above.
/// Description: Query the list of all groups.
/// Use cases: You need to get a list of groups to display.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: Available after login, unavailable after logout.
/// Related callbacks: Through the callback [ZIMGroupListQueriedCallback] can get a check list of all current group results.
///
/// @param count The number of groups to query.
/// @param config Group list query configuration.
/// @param callback Callback for querying the result of the group list.
- (void)queryGroupListWithCount:(unsigned int)count
                         config:(ZIMGroupListQueryConfig *)config
                       callback:(ZIMGroupListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryGroupList(with:config:callback:));
// clang-format on

/// Query the list of group members.
///
/// Available since: 2.0.0 and above.
/// Description: After a group is created, you can use this method to query the group member list.
/// Use cases: You need to obtain the specified group member list for display or interaction.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: Available after login, unavailable after logout.
/// Related callbacks: Through the callback [ZIMGroupMemberListQueriedCallback] can query the result of the group member list.
///
/// @param groupID The group ID of the group member list to be queried.
/// @param config Group member query configuration.
/// @param callback Callback for querying the list of group members.
- (void)queryGroupMemberListByGroupID:(NSString *)groupID
                               config:(ZIMGroupMemberQueryConfig *)config
                             callback:(ZIMGroupMemberListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryGroupMemberList(by:config:callback:));
// clang-format on

/// Query the number of group members in a specified group.
///
/// Available since: 2.2.0 or above.
/// Description: Query the number of group members in a group.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: This function can only query the group that the user has entered.
/// Related callbacks: [ZIMGroupMemberCountQueriedCallback].
///
/// @param groupID The group ID of the group to be queried.
/// @param callback Callback for querying the number of group members.
- (void)queryGroupMemberCountByGroupID:(NSString *)groupID
                              callback:(ZIMGroupMemberCountQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryGroupMemberCount(by:callback:));
// clang-format on

/// Update the group name.
///
/// Available since: 2.0.0 and above.
/// Description: After a group is created, users can call this method to change the group name.
/// Use cases: After creating a group, you need to change the group name.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: Group members and group owners can change the group name. The maximum length of the name is 100 bytes.
/// Related callbacks: Through the callback [ZIMGroupNameUpdatedCallback] can get the result of the change of name, through [zim:groupNoticeUpdated:operatedInfo:groupID:] can get update group name information.
///
/// @param groupName The new group name.
/// @param groupID The target group ID.
/// @param callback Callback for the result of updating the group name.
- (void)updateGroupName:(NSString *)groupName
                groupID:(NSString *)groupID
               callback:(ZIMGroupNameUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateGroupName(_:groupID:callback:));
// clang-format on

/// Update the group avatar URL.
///
/// Available since: 2.3.0 and above.
/// Description: After a group is created, the user can modify the group avatar URL by calling this method.
/// Use cases: After creating a group, the user needs to change the group avatar URL.
/// When to call: It can be invoked after creating a ZIM instance through [createWithAppConfig:] and logging in.
/// Restrictions: Group members and group owners can modify the group avatar, with a maximum length of 500 bytes.
/// Related callbacks: The result of changing the group name can be obtained through the [ZIMGroupAvatarUrlUpdatedCallback] callback, and the updated group avatar information can be obtained through the [zim:groupAvatarUrlUpdated:operatedInfo:groupID:] callback.
///
/// @param groupAvatarUrl The new group avatar URL.
/// @param groupID The target group ID.
/// @param callback Callback for the result of updating the group avatar URL.
- (void)updateGroupAvatarUrl:(NSString *)groupAvatarUrl
                     groupID:(NSString *)groupID
                    callback:(ZIMGroupAvatarUrlUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateGroupAvatarUrl(_:groupID:callback:));
// clang-format on

/// Update group announcements.
///
/// Available since: 2.0.0 and above.
/// Description: When a group is created, users can use this method to update the group bulletin.
/// Use cases: You need to update the group bulletin in the group.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: Only group members can update the group bulletin. The maximum character length is 300. There is no special character limit.
/// Related callbacks: Through callback [ZIMGroupNoticeUpdatedCallback] can get update group of the results announcement, announcement by [zim:groupNoticeUpdated:operatedInfo:groupID:] can get update group information.
///
/// @param groupNotice The new group notice content.
/// @param groupID The target group ID.
/// @param callback Callback for the result of updating the group notice.
- (void)updateGroupNotice:(NSString *)groupNotice
                  groupID:(NSString *)groupID
                 callback:(ZIMGroupNoticeUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateGroupNotice(_:groupID:callback:));
// clang-format on

/// Update the group alias.
///
/// Available since: 2.18.0 and above.
/// Description: After a group is created, users can call this method to change the group alias.
/// Use cases: To distinguish different group.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Related callbacks: Through the callback [ZIMGroupAliasUpdatedCallback] can get the result of the change of group alias.
///
/// @param groupAlias The new group alias.
/// @param groupID The target group ID.
/// @param callback Callback for the result of updating the group alias.
- (void)updateGroupAlias:(NSString *)groupAlias
                 groupID:(NSString *)groupID
                callback:(ZIMGroupAliasUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateGroupAlias(_:groupID:callback:));
// clang-format on

/// Update group verification mode.
///
/// Available since: 2.15.0 and above.
/// Description: When a group is created, the group owner and administrators can use this method to update the group verification mode.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
///
/// @param mode The group join mode.
/// @param groupID The target group ID.
/// @param callback Callback for the result of updating the group join mode.
- (void)updateGroupJoinMode:(ZIMGroupJoinMode)mode
                    groupID:(NSString *)groupID
                   callback:(ZIMGroupJoinModeUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateGroupJoinMode(_:groupID:callback:));
// clang-format on

/// Update group verification mode.
///
/// Available since: 2.15.0 and above.
/// Description: When a group is created, the group owner and administrators can use this method to update the group verification mode.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
///
/// @param mode The group invite mode.
/// @param groupID The target group ID.
/// @param callback Callback for the result of updating the group invite mode.
- (void)updateGroupInviteMode:(ZIMGroupInviteMode)mode
                      groupID:(NSString *)groupID
                     callback:(ZIMGroupInviteModeUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateGroupInviteMode(_:groupID:callback:));
// clang-format on

/// Update group verification mode.
///
/// Available since: 2.15.0 and above.
/// Description: After a group is created, the group owner and administrators can update the invited group verification mode through this method.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
///
/// @param mode The group be-invite mode.
/// @param groupID The target group ID.
/// @param callback Callback for the result of updating the group be-invite mode.
- (void)updateGroupBeInviteMode:(ZIMGroupBeInviteMode)mode
                        groupID:(NSString *)groupID
                       callback:(ZIMGroupBeInviteModeUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateGroupBeInviteMode(_:groupID:callback:));
// clang-format on

/// Add or update group attributes.
///
/// Available since: 2.0.0 and above.
/// Description: If a group already exists, all users of the group can use this method to set group attributes.
/// Use cases: Added extended field information about group description, such as group family, label, and industry category.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: Only group members can set group attributes.
/// Related callbacks: Through the callback [ZIMGroupAttributesOperatedCallback] can get the result of the set of attributes.
/// Related APIs: [deleteGroupAttributesByKeys:groupID:callback:] can be used to deleteGroupAttributes, [queryGroupAttributesByKeys:groupID:callback:] can be used to queryGroupAttributes, [queryGroupAllAttributesByGroupID:callback:] can be used to queryAllGroupAttributes.
///
/// @param groupAttributes The group attributes to set, in key-value pairs.
/// @param groupID The target group ID.
/// @param callback Callback for the result of setting group attributes.
- (void)setGroupAttributes:(NSDictionary<NSString *, NSString *> *)groupAttributes
                   groupID:(NSString *)groupID
                  callback:(ZIMGroupAttributesOperatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(setGroupAttributes(_:groupID:callback:));
// clang-format on

/// Delete group attributes.
///
/// Available since: 2.0.0 and above.
/// Description: When a group already exists, you can use this method to delete group attributes. Both the master and members of the interface group can be invoked.
/// Use cases: Deleted the extended field of the group description.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: Only group members can delete group attributes.
/// Related callbacks: Through the callback [ZIMGroupAttributesOperatedCallback] can delete the result of the group of attributes.
/// Related APIs: You can use [setGroupAttributes:groupID:callback:] to setGroupAttributes, [queryGroupAttributesByKeys:groupID:callback:] to queryGroupAttributes, and [queryAllGroupAttributes] to queryAllGroupAttributes.
///
/// @param keys The list of group attribute keys to delete.
/// @param groupID The target group ID.
/// @param callback Callback for the result of deleting group attributes.
- (void)deleteGroupAttributesByKeys:(NSArray<NSString *> *)keys
                            groupID:(NSString *)groupID
                           callback:(ZIMGroupAttributesOperatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(deleteGroupAttributes(by:groupID:callback:));
// clang-format on

/// Query group attributes by keys.
///
/// Available since: 2.0.0 and above.
/// Description: After a group is created, you can use this method to query the specified group attributes.
/// Use cases: You need to query the scenarios to display the specified group attributes.
/// When to call: After creating a ZIM instance with [createWithAppConfig:] and logging in with [loginWithUserID:config:callback:].
/// Restrictions: Available after login, unavailable after logout.
/// Related callbacks: Through the callback [ZIMGroupAttributesQueriedCallback] can get query attributes of the specified group of results.
/// Related APIs: [queryAllGroupAttributes] Queries all group attributes.
///
/// @param keys The list of group attribute keys to query.
/// @param groupID The target group ID.
/// @param callback Callback for the result of querying group attributes.
- (void)queryGroupAttributesByKeys:(NSArray<NSString *> *)keys
                           groupID:(NSString *)groupID
                          callback:(ZIMGroupAttributesQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryGroupAttributes(by:groupID:callback:));
// clang-format on

/// Query all attributes of the group.
///
/// Available since: 2.0.0 and above.
/// Description: After a group is created, you can use this method to query all group attributes.
/// Use cases: Scenarios where all group attributes need to be queried.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Related callbacks: Through callback can get query [ZIMGroupAttributesQuriedCallback] all the results of the group of attributes.
/// Related APIs: [queryGroupAttributesByKeys:groupID:callback:] Queries the attributes of the specified group.
///
/// @param groupID The target group ID.
/// @param callback Callback for the result of querying all group attributes.
- (void)queryGroupAllAttributesByGroupID:(NSString *)groupID
                                callback:(ZIMGroupAttributesQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryGroupAllAttributes(by:callback:));
// clang-format on

/// Set the group member role.
///
/// Available since: 2.0.0 and above.
/// Description: After a group is created, you can use this method to set the roles of group members.
/// Use cases: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// When to call: If the primary role of a group is 1 and the default role of other members is 3, you can invoke this interface to change the role.
/// Caution: The role of the group owner is 1, the role of the administrator is 2, and the role of the normal member is 3. You can modify it by calling this interface, but the role cannot be changed to 1. If you need to customize the role, it is recommended to set the value to 100 or higher, and its permissions will be the same as those of normal members.
/// Restrictions: Non-group master unavailable.
/// Related callbacks: Through the callback [ZIMGroupMemberRoleUpdatedCallback] can be set up to get the results of the group of members of the role.
///
/// @param role The role value to set for the group member.
/// @param forUserID The user ID of the target group member.
/// @param groupID The target group ID.
/// @param callback Callback for the result of setting the group member role.
- (void)setGroupMemberRole:(ZIMGroupMemberRole)role
                 forUserID:(NSString *)forUserID
                   groupID:(NSString *)groupID
                  callback:(ZIMGroupMemberRoleUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(setGroupMemberRole(_:forUserID:groupID:callback:));
// clang-format on

/// Set the group member nickname.
///
/// Available since: 2.0.0 and above.
/// Description: After a group is created, you can use this method to set nicknames for group members.
/// Use cases: Nicknames need to be set for group members.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Caution: A group member nickname can contain a maximum of 100 characters.
/// Restrictions: Available after login, unavailable after logout. The owner of a group can change his or her own nickname, while the members can change only their own nickname.
/// Related callbacks: Through the callback [ZIMGroupMemberNicknameUpdatedCallback] can be set up to get the results of the group members nickname.
///
/// @param nickname The new group member nickname.
/// @param forUserID The user ID of the target group member.
/// @param groupID The target group ID.
/// @param callback Callback for the result of setting the group member nickname.
- (void)setGroupMemberNickname:(NSString *)nickname
                     forUserID:(NSString *)forUserID
                       groupID:(NSString *)groupID
                      callback:(ZIMGroupMemberNicknameUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(setGroupMemberNickname(_:forUserID:groupID:callback:));
// clang-format on

/// Mute a group.
///
/// Available since: 2.14.0 and above.
/// Description: Once a group is created, the group administrator can call this interface to implement group muting and unmuting.
/// Use cases: After creating a group, users need to change the mute status of the group.
/// When to call: This can be called after a ZIM instance is created using [createWithAppConfig:] and logged into the group.
/// Restrictions: This can be called by the group owner and group administrators.
/// Related callbacks: The result of changing the group mute status can be obtained through the [ZIMGroupMutedCallback] callback. The updated group mute status information can be obtained through [zim:groupMutedInfoUpdated:operatedInfo:groupID:].
///
/// @param isMute Whether to mute. [YES] means mute, [NO] means unmute.
/// @param groupID The target group ID.
/// @param config Group mute configuration.
/// @param callback Callback for the result of muting/unmuting the group.
- (void)muteGroup:(BOOL)isMute
          groupID:(NSString *)groupID
           config:(ZIMGroupMuteConfig *)config
         callback:(ZIMGroupMutedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(muteGroup(_:groupID:config:callback:));
// clang-format on

/// Mute group members.
///
/// Available since: 2.14.0 and above.
/// Description: Once a group is created, the group administrator can call this interface to implement group members muting and unmuting.
/// Use cases: After creating a group, users need to change the mute status of the group members.
/// When to call: This can be called after a ZIM instance is created using [createWithAppConfig:] and logged into the group.
/// Restrictions: This can be called by the group owner and group administrators.
/// Related callbacks: The result of changing the group members mute status can be obtained through the [ZIMGroupMembersMutedCallback] callback. The updated group members mute status information can be obtained through [zim:groupMemberInfoUpdated:operatedInfo:groupID:].
///
/// @param isMute Whether to mute. [YES] means mute, [NO] means unmute.
/// @param userIDs The list of user IDs to mute/unmute.
/// @param groupID The target group ID.
/// @param config Group member mute configuration.
/// @param callback Callback for the result of muting/unmuting group members.
- (void)muteGroupMembers:(BOOL)isMute
                 userIDs:(NSArray<NSString *> *)userIDs
                 groupID:(NSString *)groupID
                  config:(ZIMGroupMemberMuteConfig *)config
                callback:(ZIMGroupMembersMutedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(muteGroupMembers(_:userIDs:groupID:config:callback:));
// clang-format on

/// Query the list of group muted members.
///
/// Available since: 2.14.0 and above.
/// Description: After a group is created, you can use this method to query the group muted member list.
/// Use cases: You need to obtain the specified group muted member list for display or interaction.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Restrictions: Available after login, unavailable after logout.
/// Related callbacks: Through the callback [ZIMGroupMembersMutedCallback] can query the result of the group muted member list.
///
/// @param groupID The target group ID.
/// @param config Group muted member list query configuration.
/// @param callback Callback for the result of querying the group muted member list.
- (void)queryGroupMemberMutedListByGroupID:(NSString *)groupID
                                    config:(ZIMGroupMemberMutedListQueryConfig *)config
                                  callback:(ZIMGroupMemberMutedListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryGroupMemberMutedList(by:config:callback:));
// clang-format on

/// Query the list of group message read members.
///
/// Available since: 2.5.0 and above.
/// Description: This method can query the specific read member list of a message sent by a group.
/// Use cases: Developers can use this method to query the specific read member list of a message they send.
/// When to call: Callable after login.
/// Restrictions: only supports querying the messages sent by the local end, and the receipt status of the messages is not NONE and UNKNOWN. If the user is not in the group, or has been kicked out of the group, the corresponding member list cannot be found.
/// Related callbacks: [ZIMGroupMessageReceiptMemberListQueriedCallback].
/// Related APIs: If you need to query the receipt status of a certain message or only need to query the read/unread count, you can query through the interface [queryMessageReceiptsInfoByMessageList:conversationID:conversationType:callback:].
///
/// @deprecated This API was deprecated in 3.1.0. Please use [queryGroupMessageReceiptMemberListByMessage:groupID:count:config:callback:] instead.
/// @param message The group message to query the read member list of.
/// @param groupID The target group ID.
/// @param config Group message receipt member query configuration.
/// @param callback Callback for the result of querying the group message read member list.
- (void)queryGroupMessageReceiptReadMemberListByMessage:(ZIMMessage *)message
                                                groupID:(NSString *)groupID
                                                 config:(ZIMGroupMessageReceiptMemberQueryConfig *)
                                                            config
                                               callback:
                                                   (ZIMGroupMessageReceiptMemberListQueriedCallback)
                                                       callback
    DEPRECATED_MSG_ATTRIBUTE("This API was deprecated in 3.1.0. Please use "
                             "[queryGroupMessageReceiptMemberList] instead.")
    // clang-format off
    NS_SWIFT_NAME(queryGroupMessageReceiptReadMemberList(by:groupID:config:callback:));
// clang-format on

/// Query the list of group message unread members.
///
/// Available since: 2.5.0 and above.
/// Description: This method can query the specific unread member list of a message sent by a group.
/// Use cases: Developers can use this method to query the specific unread member list of a message they send.
/// When to call: Callable after login.
/// Restrictions: only supports querying the messages sent by the local end, and the receipt status of the messages is not NONE. If the user is not in the group, or has been kicked out of the group, the corresponding member list cannot be found.
/// Related callbacks: [ZIMGroupMessageReceiptMemberListQueriedCallback].
/// Related APIs: If you need to query the receipt status of a certain message or only need to query the read/unread count, you can query through the interface [queryMessageReceiptsInfoByMessageList:conversationID:conversationType:callback:].
///
/// @deprecated This API was deprecated in 3.1.0. Please use [queryGroupMessageReceiptMemberListByMessage:groupID:count:config:callback:] instead.
/// @param message The group message to query the unread member list of.
/// @param groupID The target group ID.
/// @param config Group message receipt member query configuration.
/// @param callback Callback for the result of querying the group message unread member list.
- (void)
    queryGroupMessageReceiptUnreadMemberListByMessage:(ZIMMessage *)message
                                              groupID:(NSString *)groupID
                                               config:
                                                   (ZIMGroupMessageReceiptMemberQueryConfig *)config
                                             callback:
                                                 (ZIMGroupMessageReceiptMemberListQueriedCallback)
                                                     callback
    DEPRECATED_MSG_ATTRIBUTE("This API was deprecated in 3.1.0. Please use "
                             "[queryGroupMessageReceiptMemberList] instead.")
    // clang-format off
    NS_SWIFT_NAME(queryGroupMessageReceiptUnreadMemberList(by:groupID:config:callback:));
// clang-format on

/// Query the receipt member list of a group message.
///
/// Available since: 3.1.0 and above.
/// Description: This method can query the specific unread member list, read member list, or delivered member list of a message sent by yourself in a group.
/// Use cases: Developers can use this method to query and display the specific receipt member lists of a message they sent, enabling the UI to separately show the unread, read, and delivered member lists for that message.
/// Restrictions: Only supports querying messages sent by the local end, and the receipt status of the messages must not be NONE. If the user is not in the group, or has been kicked out of the group, the corresponding member list cannot be found.
/// Caution: If you only need to query the receipt status of a message or just the read/unread count, use [queryMessageReceiptsInfoByMessageList:conversationID:conversationType:callback:] instead.
///
/// @param message The group message to query the receipt member list of.
/// @param groupID The target group ID.
/// @param count The number of members to query per page, up to 100.
/// @param config Query configuration for the group message receipt member list.
/// @param callback Callback for the result of querying the group message receipt member list.
- (void)
    queryGroupMessageReceiptMemberListByMessage:(ZIMMessage *)message
                                        groupID:(NSString *)groupID
                                          count:(unsigned int)count
                                         config:
                                             (nullable ZIMGroupMessageReceiptMemberListQueryConfig
                                                  *)config
                                       callback:
                                           (ZIMGroupMessageReceiptMemberListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryGroupMessageReceiptMemberList(by:groupID:count:config:callback:));
// clang-format on

/// Search local groups.
///
/// Available since: 2.9.0 and above.
/// Description: This method is used to search for local groups.
/// Use cases: When you need to search for local groups by keywords or other criteria, you can call this interface to search.
/// When to call: After calling [loginWithUserID:config:callback:]
/// Restrictions: Takes effect after login, becomes invalid after logout.
/// Related callbacks: [ZIMGroupsSearchedCallback].
///
/// @param config Configuration for searching groups.
/// @param callback Callback of the search groups result.
- (void)searchLocalGroupsWithConfig:(ZIMGroupSearchConfig *)config
                           callback:(ZIMGroupsSearchedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(searchLocalGroups(with:callback:));
// clang-format on

/// Search local group members.
///
/// Available since: 2.9.0 and above.
/// Description: This method is used to search for group members.
/// Use cases: When you need to search for local group members by keywords or other criteria, you can call this interface to search.
/// Restrictions: Takes effect after login, becomes invalid after logout.
/// Related callbacks: [ZIMGroupMembersSearchedCallback].
///
/// @param groupID Group ID of the joined group.
/// @param config The configuration for searching group members.
/// @param callback Callback of the search group members result.
- (void)searchLocalGroupMembersByGroupID:(NSString *)groupID
                                  config:(ZIMGroupMemberSearchConfig *)config
                                callback:(ZIMGroupMembersSearchedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(searchLocalGroupMembers(by:config:callback:));
// clang-format on

/// Send an application to join the group.
///
/// Available since: 2.15.0 and above.
/// Description: When a group's joinMode is Auth, users can apply to join the group through this method.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
///
/// @param groupID The group ID to apply to join.
/// @param config Group join application configuration.
/// @param callback Callback for the result of sending the group join application.
- (void)sendGroupJoinApplicationToGroupID:(NSString *)groupID
                                   config:(ZIMGroupJoinApplicationSendConfig *)config
                                 callback:(ZIMGroupJoinApplicationSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(sendGroupJoinApplication(to:config:callback:));
// clang-format on

/// Accept an application to join the group.
///
/// Available since: 2.15.0 and above.
/// Description: When a group's joinMode requires Auth, after an external user sends a group application, the group owner or administrator can agree to the application through this method.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
///
/// @param userID The user ID of the applicant.
/// @param groupID The target group ID.
/// @param config Configuration for accepting the group join application.
/// @param callback Callback for the result of accepting the group join application.
- (void)acceptGroupJoinApplicationFromUserID:(NSString *)userID
                                     groupID:(NSString *)groupID
                                      config:(ZIMGroupJoinApplicationAcceptConfig *)config
                                    callback:(ZIMGroupJoinApplicationAcceptedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(acceptGroupJoinApplication(from:groupID:config:callback:));
// clang-format on

/// Reject an application to join the group.
///
/// Available since: 2.15.0 and above.
/// Description: When a group's joinMode is Auth, the group owner or administrator can reject to the user's application to join the group through this method.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
///
/// @param userID The user ID of the applicant.
/// @param groupID The target group ID.
/// @param config Configuration for rejecting the group join application.
/// @param callback Callback for the result of rejecting the group join application.
- (void)rejectGroupJoinApplicationFromUserID:(NSString *)userID
                                     groupID:(NSString *)groupID
                                      config:(ZIMGroupJoinApplicationRejectConfig *)config
                                    callback:(ZIMGroupJoinApplicationRejectedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(rejectGroupJoinApplication(from:groupID:config:callback:));
// clang-format on

/// Send an application to invite the group.
///
/// Available since: 2.15.0 and above.
/// Description: When a group's invitation verification mode requires approval by the invitee, group members can send invitations to the group through this method.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
///
/// @param userIDs The list of user IDs to invite.
/// @param groupID The target group ID.
/// @param config Group invite application configuration.
/// @param callback Callback for the result of sending group invite applications.
- (void)sendGroupInviteApplicationsToUserIDs:(NSArray<NSString *> *)userIDs
                                     groupID:(NSString *)groupID
                                      config:(ZIMGroupInviteApplicationSendConfig *)config
                                    callback:(ZIMGroupInviteApplicationsSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(sendGroupInviteApplications(to:groupID:config:callback:));
// clang-format on

/// Accept an application to invite to the group.
///
/// Available since: 2.15.0 and above.
/// Description: When a group's beInviteMode mode is Auth, users outside the group can accept the invitation through this method and become group members after receiving the group invitation.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
///
/// @param inviterUserID The user ID of the inviter.
/// @param groupID The target group ID.
/// @param config Configuration for accepting the group invite application.
/// @param callback Callback for the result of accepting the group invite application.
- (void)acceptGroupInviteApplicationFromInviterUserID:(NSString *)inviterUserID
                                              groupID:(NSString *)groupID
                                               config:
                                                   (ZIMGroupInviteApplicationAcceptConfig *)config
                                             callback:
                                                 (ZIMGroupInviteApplicationAcceptedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(acceptGroupInviteApplication(from:groupID:config:callback:));
// clang-format on

/// Reject an application to invite to the group.
///
/// Available since: 2.15.0 and above.
/// Description: When a group's beInviteMode requires Auth, users invited to the group can reject the invitation through this method.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
///
/// @param inviterUserID The user ID of the inviter.
/// @param groupID The target group ID.
/// @param config Configuration for rejecting the group invite application.
/// @param callback Callback for the result of rejecting the group invite application.
- (void)rejectGroupInviteApplicationFromInviterUserID:(NSString *)inviterUserID
                                              groupID:(NSString *)groupID
                                               config:
                                                   (ZIMGroupInviteApplicationRejectConfig *)config
                                             callback:
                                                 (ZIMGroupInviteApplicationRejectedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(rejectGroupInviteApplication(from:groupID:config:callback:));
// clang-format on

/// Query the group application list.
///
/// Available since: 2.15.0 and above.
/// Description: The query results include your own application to join the group and your application to be invited to join the group. When the user is a group owner or administrator, the query results will also include other people's applications to join the group and their own applications to invite others to the group.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
///
/// @param config Group application list query configuration.
/// @param callback Callback for the result of querying the group application list.
- (void)queryGroupApplicationListWithConfig:(ZIMGroupApplicationListQueryConfig *)config
                                   callback:(ZIMGroupApplicationListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryGroupApplicationList(with:callback:));
// clang-format on

/// Query the application list of the specified group.
///
/// Available since: 3.3.0 and above.
/// Description: Query the review list of the specified group, which contains the join applications (including pending and processed ones) and the invitations sent by self, returning from the newest to the oldest page by page. The query synchronizes incremental data from the server first and merges it into local storage, then returns the result from local storage by page; invitations sent by others are not included.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Caution: Pass 0 to the config's nextFlag to query the latest page, and pass the nextFlag returned by the previous page callback to query the next page. The nextFlag returned by the callback being 0 means the list has been fully pulled. The config can be omitted or passed as null/nil on most platforms (on C++, explicitly pass a default-constructed config object), in which case the default configuration is used (nextFlag is 0, querying from the latest page). There is no hard upper limit on the page size and the SDK does not clamp it locally (the count is used directly as the local page size); it is recommended to be no more than 30 per page. The count must be a positive integer; passing 0 returns an empty list. If the server synchronization fails but local data exists, the local data is still returned with a success code, and the SDK retries the synchronization in the background with backoff until it succeeds once, notifying data updates through the [zim:groupApplicationListChanged:action:] / [zim:groupApplicationUpdated:] events.
/// Related callbacks: The result is obtained through the [ZIMGroupApplicationListQueriedCallback] callback.
///
/// @param groupID The target group ID.
/// @param count The number of applications to query. When the outer count is passed, there is no need to fill in config.count; if both are filled, the outer count takes precedence.
/// @param config Group application list query configuration.
/// @param callback Callback for the result of querying the application list of the specified group.
- (void)queryGroupApplicationListByGroupID:(NSString *)groupID
                                     count:(unsigned int)count
                                    config:(nullable ZIMGroupApplicationListQueryConfig *)config
                                  callback:(ZIMGroupApplicationListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryGroupApplicationList(by:count:config:callback:));
// clang-format on

/// Query the self group application list.
///
/// Available since: 3.3.0 and above.
/// Description: Query your own applications to join groups and the invitations you received, returning from the newest to the oldest page by page. The query synchronizes incremental data from the server first and merges it into local storage, then returns the result from local storage by page; to query the invitations you sent, use the review list query of the specified group.
/// When to call: The ZIM instance can be invoked after being created by [createWithAppConfig:] and logged in.
/// Caution: Pass 0 to the config's nextFlag to query the latest page, and pass the nextFlag returned by the previous page callback to query the next page. The nextFlag returned by the callback being 0 means the list has been fully pulled. The config can be omitted or passed as null/nil on most platforms (on C++, explicitly pass a default-constructed config object), in which case the default configuration is used (nextFlag is 0, querying from the latest page). There is no hard upper limit on the page size and the SDK does not clamp it locally (the count is used directly as the local page size); it is recommended to be no more than 30 per page. The count must be a positive integer; passing 0 returns an empty list. If the server synchronization fails but local data exists, the local data is still returned with a success code, and the SDK retries the synchronization in the background with backoff until it succeeds once, and data updates are notified by the existing application list events.
/// Related callbacks: The result is obtained through the [ZIMGroupSelfApplicationListQueriedCallback] callback.
///
/// @param count The number of applications to query (the query configuration does not contain count; the number is passed only through this parameter).
/// @param config Self group application list query configuration.
/// @param callback Callback for the result of querying the self group application list.
- (void)
    queryGroupSelfApplicationListWithCount:(unsigned int)count
                                    config:(nullable ZIMGroupSelfApplicationListQueryConfig *)config
                                  callback:(ZIMGroupSelfApplicationListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryGroupSelfApplicationList(with:config:callback:));
// clang-format on

/// Initiate a call invitation.
///
/// Available since: 2.0.0 and above.
/// Description: When the caller initiates a call invitation, the called party can use [callAcceptWithCallID:config:callback:] to accept the call invitation or [callRejectWithCallID:config:callback:] to reject the invitation.
/// Use cases: When you need to initiate a call invitation, you can create a unique callid through this interface to maintain this call invitation.
/// When to call: It can be called after creating a ZIM instance through [createWithAppConfig:].
/// Caution: The call invitation has a timeout period, and the call invitation will end when the timeout period expires.
/// Related callbacks: [ZIMCallInvitationSentCallback].
///
/// @param invitees The list of invitee user IDs.
/// @param config Call invitation configuration.
/// @param callback Callback for the result of initiating a call invitation.
- (void)callInviteWithInvitees:(NSArray<NSString *> *)invitees
                        config:(ZIMCallInviteConfig *)config
                      callback:(ZIMCallInvitationSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(callInvite(with:config:callback:));
// clang-format on

/// Cancel the call invitation.
///
/// Available since: 2.0.0 and above.
/// Description: After the caller initiates a call invitation, the call invitation can be canceled through this interface before the timeout period.
/// Use cases: When you need to cancel the call invitation initiated before, you can cancel the call invitation through this interface.
/// When to call: It can be called after creating a ZIM instance through [createWithAppConfig:].
/// Caution: Canceling the call invitation after the timeout period of the call invitation expires will fail.
/// Related callbacks: [ZIMCallCancelSentCallback].
///
/// @param invitees The list of invitee user IDs to cancel the invitation for.
/// @param callID The call invitation ID to cancel.
/// @param config Call cancel configuration.
/// @param callback Callback for the result of canceling the call invitation.
- (void)callCancelWithInvitees:(NSArray<NSString *> *)invitees
                        callID:(NSString *)callID
                        config:(ZIMCallCancelConfig *)config
                      callback:(ZIMCallCancelSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(callCancel(with:callID:config:callback:));
// clang-format on

/// Accept the call invitation.
///
/// Available since: 2.0.0 and above.
/// Description: When the calling party initiates a call invitation, the called party can accept the call invitation through this interface.
/// Use cases: When you need to accept the call invitation initiated earlier, you can accept the call invitation through this interface.
/// When to call: It can be called after creating a ZIM instance through [createWithAppConfig:].
/// Caution: The callee will fail to accept an uninvited callid.
/// Related callbacks: [ZIMCallAcceptanceSentCallback].
///
/// @param callID The call invitation ID to accept.
/// @param config Call accept configuration.
/// @param callback Callback to accept call invitation.
- (void)callAcceptWithCallID:(NSString *)callID
                      config:(ZIMCallAcceptConfig *)config
                    callback:(ZIMCallAcceptanceSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(callAccept(with:config:callback:));
// clang-format on

/// Reject the call invitation.
///
/// Available since: 2.0.0 and above.
/// Description: When the calling party initiates a call invitation, the called party can reject the call invitation through this interface.
/// Use cases: When you need to reject the call invitation initiated earlier, you can use this interface to reject the call invitation.
/// When to call: It can be called after creating a ZIM instance through [createWithAppConfig:].
/// Caution: The callee will fail to reject the uninvited callid.
/// Related callbacks: [ZIMCallRejectionSentCallback].
///
/// @param callID The ID of the call invitation to be rejected.
/// @param config Related configuration for rejecting call invitations.
/// @param callback Callback for rejecting call invitations.
- (void)callRejectWithCallID:(NSString *)callID
                      config:(ZIMCallRejectConfig *)config
                    callback:(ZIMCallRejectionSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(callReject(with:config:callback:));
// clang-format on

/// Invite other users to join the call invitation.
///
/// Available since: 2.9.0 and above.
/// Description: In the advanced mode, when the master calls the call invitation, users in the call can continue to invite other users to join the call through the interface，Or after the called party accepts the advanced mode call invitation.
/// When to call: After calling [callInviteWithInvitees:config:callback:] to initiate a call invitation in advanced mode.
/// Caution: User calls that are not in the call will fail. ZIM SDK has no relevant business logic after accepting. Developers can customize the development logic after adding calls. By default, a call can contain a maximum of 9 users.
/// Related callbacks: [ZIMCallingInvitationSentCallback].
///
/// @param invitees The list of user IDs to invite into the call.
/// @param callID The current call invitation ID.
/// @param config Configuration for inviting during an active call.
/// @param callback Callback for the result of inviting other users to join the call.
- (void)callingInviteWithInvitees:(NSArray<NSString *> *)invitees
                           callID:(NSString *)callID
                           config:(ZIMCallingInviteConfig *)config
                         callback:(ZIMCallingInvitationSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(callingInvite(with:callID:config:callback:));
// clang-format on

/// Join an advanced mode call, or switch the main device for the advanced mode call (multi-terminal login only).
///
/// Available since: 2.12.0.
/// Description: After create an advanced mode call invitation, you can invoke this interface to join the call or switch the primary device.
/// Use cases: Users who are not in the call join the call, and users who are already in the call switch to the primary device.
/// When to call: Need to be invoked after logged in.
///
/// @param callID The call invitation ID to join.
/// @param config Call join configuration.
/// @param callback Callback for the result of joining the call.
- (void)callJoin:(NSString *)callID
          config:(ZIMCallJoinConfig *)config
        callback:(ZIMCallJoinSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(callJoin(by:config:callback:));
// clang-format on

/// Quit the current call invitation.
///
/// Available since: 2.9.0 and above.
/// Description: When the Lord's call initiates the invitation and is called and accepts it, the current call can be exited through the interface.
/// When to call: It can be called after creating a ZIM instance through [createWithAppConfig:].
/// Caution: The callee will fail to quit the uninvited callid.
/// Related callbacks: [ZIMCallQuitSentCallback].
///
/// @param callID The call invitation ID to quit.
/// @param config Call quit configuration.
/// @param callback Callback for the result of quitting the call.
- (void)callQuit:(NSString *)callID
          config:(ZIMCallQuitConfig *)config
        callback:(ZIMCallQuitSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(callQuit(by:config:callback:));
// clang-format on

/// End the call invitation.
///
/// Available since: 2.9.0 and above.
/// Description: End The call in advanced mode.
/// When to call: The call was in advanced mode and the user status was Accepted.
/// Caution: User calls that are not in the call will fail. ZIM SDK Does not have service logic after the call ends, and developers can customize the development logic after the end.
/// Related callbacks: [ZIMCallEndSentCallback].
///
/// @param callID The call invitation ID to end.
/// @param config Call end configuration.
/// @param callback Callback for the result of ending the call.
- (void)callEnd:(NSString *)callID
         config:(ZIMCallEndConfig *)config
       callback:(ZIMCallEndSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(callEnd(by:config:callback:));
// clang-format on

/// Query the call invitation list.
///
/// Available since: 2.9.0 and above.
/// Description: Users can call the call invitation list through the query.
/// Use cases: Users can use the query call invitation list for interface display or other functions.
/// When to call: Run [createWithAppConfig:] to create a ZIM instance, which can be invoked after login.
/// Related callbacks: [ZIMCallInvitationListQueriedCallback].
///
/// @param config Call invitation list query configuration.
/// @param callback Callback for the result of querying the call invitation list.
- (void)queryCallInvitationListWithConfig:(ZIMCallInvitationQueryConfig *)config
                                 callback:(ZIMCallInvitationListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryCallInvitationList(with:callback:));
// clang-format on

/// Add friends directly.
///
/// Available since: 2.14.0 or above.
/// Description: Through this interface, a user with the specified userID can be added to the friend list.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [zim:friendListChanged:action:].
///
/// @param userID The user ID to add as a friend.
/// @param config Friend add configuration.
/// @param callback Callback for the result of adding a friend.
- (void)addFriendByUserID:(NSString *)userID
                   config:(ZIMFriendAddConfig *)config
                 callback:(ZIMFriendAddedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(addFriend(by:config:callback:));
// clang-format on

/// Delete friends.
///
/// Available since: 2.14.0 or above.
/// Description: Through this interface, the specified user can be deleted from the friend list.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [zim:friendListChanged:action:].
///
/// @param userIDs The list of friend user IDs to delete.
/// @param config Friend delete configuration.
/// @param callback Callback for the result of deleting friends.
- (void)deleteFriendsByUserIDs:(NSArray<NSString *> *)userIDs
                        config:(ZIMFriendDeleteConfig *)config
                      callback:(ZIMFriendsDeletedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(deleteFriends(by:config:callback:));
// clang-format on

/// Check friend relationships.
///
/// Available since: 2.14.0 or above.
/// Description: Through this interface, you can check the friend relationship with the specified user.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [ZIMFriendsRelationCheckedCallback].
///
/// @param userIDs The list of user IDs to check friend relationships with.
/// @param config Friend relation check configuration.
/// @param callback Callback for the result of checking friend relationships.
- (void)checkFriendsRelationByUserIDs:(NSArray<NSString *> *)userIDs
                               config:(ZIMFriendRelationCheckConfig *)config
                             callback:(ZIMFriendsRelationCheckedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(checkFriendsRelation(by:config:callback:));
// clang-format on

/// Update friend alias.
///
/// Available since: 2.14.0 or above.
/// Description: Through this interface, the specified userID user can update the alias.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [ZIMFriendAliasUpdatedCallback].
///
/// @param friendAlias The new friend alias.
/// @param userID The user ID of the friend to update the alias for.
/// @param callback Callback for the result of updating the friend alias.
- (void)updateFriendAlias:(NSString *)friendAlias
                   userID:(NSString *)userID
                 callback:(ZIMFriendAliasUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateFriendAlias(_:userID:callback:));
// clang-format on

/// Update friend attributes.
///
/// Available since: 2.14.0 or above.
/// Description: Through this interface, the specified userID user can update the attributes.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
///
/// @param friendAttributes The friend attributes to update, in key-value pairs.
/// @param userID The user ID of the friend to update attributes for.
/// @param callback Callback for the result of updating friend attributes.
- (void)updateFriendAttributes:(NSDictionary<NSString *, NSString *> *)friendAttributes
                        userID:(NSString *)userID
                      callback:(ZIMFriendAttributesUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateFriendAttributes(_:userID:callback:));
// clang-format on

/// Query friend information in batches.
///
/// Available since: 2.14.0 or above.
/// Description: If you need to query the information of a group of designated friends for display, you can query it through this interface.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [ZIMFriendListQueriedCallback].
///
/// @param userIDs The list of friend user IDs to query information for.
/// @param callback Callback for the result of querying friend information.
- (void)queryFriendsInfoByUserIDs:(NSArray<NSString *> *)userIDs
                         callback:(ZIMFriendsInfoQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryFriendsInfo(by:callback:));
// clang-format on

/// Query the friends list.
///
/// Available since: 2.14.0 or above.
/// Description: The list of friends that need to be paged can be queried through this interface.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [ZIMFriendListQueriedResult].
///
/// @param config Friend list query configuration.
/// @param callback Callback for the result of querying the friends list.
- (void)queryFriendListWithConfig:(ZIMFriendListQueryConfig *)config
                         callback:(ZIMFriendListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryFriendList(with:callback:));
// clang-format on

/// Search local friends.
///
/// Available since: 2.14.0 or above.
/// Description: Through this interface, you can search for local friend information based on keywords.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [ZIMFriendsSearchedCallback].
///
/// @param config Friend search configuration.
/// @param callback Callback for the result of searching local friends.
- (void)searchLocalFriendsWithConfig:(ZIMFriendSearchConfig *)config
                            callback:(ZIMFriendsSearchedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(searchLocalFriends(with:callback:));
// clang-format on

/// Send a friend application.
///
/// Available since: 2.14.0 and above.
/// Description: When the user needs to initiate a friend application, he can initiate a friend application to the other party through [sendFriendApplicationToUserID:config:callback:].
/// Use cases: When you need to initiate a friend request for a user, you can call this interface.
/// When to call: It can be called after creating a ZIM instance through [createWithAppConfig:].
/// Related callbacks: [zim:friendApplicationListChanged:action:].
///
/// @param userID The user ID to send the friend application to.
/// @param config Friend application configuration.
/// @param callback Callback for the result of sending the friend application.
- (void)sendFriendApplicationToUserID:(NSString *)userID
                               config:(ZIMFriendApplicationSendConfig *)config
                             callback:(ZIMFriendApplicationSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(sendFriendApplication(to:config:callback:));
// clang-format on

/// Accept a friend application.
///
/// Available since: 2.14.0 or above.
/// Description: After receiving the friend application, accept the friend application through this interface.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [ZIMFriendApplicationAcceptedCallback].
///
/// @param userID The user ID of the friend application sender.
/// @param config Configuration for accepting the friend application.
/// @param callback Callback for the result of accepting the friend application.
- (void)acceptFriendApplicationFromUserID:(NSString *)userID
                                   config:(ZIMFriendApplicationAcceptConfig *)config
                                 callback:(ZIMFriendApplicationAcceptedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(acceptFriendApplication(from:config:callback:));
// clang-format on

/// Reject a friend application.
///
/// Available since: 2.14.0 or above.
/// Description: After receiving the friend application, reject the friend application through this interface.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [ZIMFriendApplicationRejectedCallback].
///
/// @param userID The user ID of the friend application sender.
/// @param config Configuration for rejecting the friend application.
/// @param callback Callback for the result of rejecting the friend application.
- (void)rejectFriendApplicationFromUserID:(NSString *)userID
                                   config:(ZIMFriendApplicationRejectConfig *)config
                                 callback:(ZIMFriendApplicationRejectedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(rejectFriendApplication(from:config:callback:));
// clang-format on

/// Query the friend application list.
///
/// Available since: 2.14.0 or above.
/// Description: If you need to paginate to query the list of friend applications, you can query through this interface.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [ZIMFriendApplicationListQueriedCallback].
///
/// @param config Friend application list query configuration.
/// @param callback Callback for the result of querying the friend application list.
- (void)queryFriendApplicationListWithConfig:(ZIMFriendApplicationListQueryConfig *)config
                                    callback:(ZIMFriendApplicationListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryFriendApplicationList(with:callback:));
// clang-format on

/// Add users to the blacklist.
///
/// Available since: 2.13.0 or above.
/// Description: Through this interface, a user with the specified userID can be added to the blacklist.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [ZIMBlacklistUsersAddedCallback].
/// Restrictions: The number of userID passed in at one time cannot exceed 20.
///
/// @param userIDs The list of user IDs to add to the blacklist.
/// @param callback Callback for the result of adding users to the blacklist.
- (void)addUsersToBlacklistWithUserIDs:(NSArray<NSString *> *)userIDs
                              callback:(ZIMBlacklistUsersAddedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(addUsersToBlacklist(with:callback:));
// clang-format on

/// Remove the user from the blacklist.
///
/// Available since: 2.13.0 or above.
/// Description: Through this interface, the user with the specified userID can be removed from the blacklist.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [ZIMBlacklistUsersRemovedCallback].
/// Restrictions: The number of userID passed in at one time cannot exceed 20.
///
/// @param userIDs The list of user IDs to remove from the blacklist.
/// @param callback Callback for the result of removing users from the blacklist.
- (void)removeUsersFromBlacklistWithUserIDs:(NSArray<NSString *> *)userIDs
                                   callback:(ZIMBlacklistUsersRemovedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(removeUsersFromBlacklist(with:callback:));
// clang-format on

/// Query the blacklist.
///
/// Available since: 2.13.0 or above.
/// Description: Query the blacklist.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [ZIMBlacklistQueriedCallback].
///
/// @param config Blacklist query configuration.
/// @param callback Callback for the result of querying the blacklist.
- (void)queryBlacklistWithConfig:(ZIMBlacklistQueryConfig *)config
                        callback:(ZIMBlacklistQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryBlacklist(with:callback:));
// clang-format on

/// Check if the user is on the blacklist.
///
/// Available since: 2.13.0 or above.
/// Description: Through this interface, you can check whether a certain userID is on the blacklist.
/// When to call: It is available only after calling [createWithAppConfig:] to create the instance and then calling [loginWithUserID:config:callback:] to login.
/// Related callbacks: [ZIMBlacklistCheckedCallback].
///
/// @param userID The user ID to check whether it is on the blacklist.
/// @param callback Callback for the result of checking if the user is on the blacklist.
- (void)checkUserIsInBlacklistByUserID:(NSString *)userID
                              callback:(ZIMBlacklistCheckedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(checkUserIsInBlacklist(by:callback:));
// clang-format on

/// Create a community.
///
/// Available since: 3.0.0.
/// Description: Create a community-type group that supports massive members interacting simultaneously.
/// Use cases: Used to create a large-scale social group that supports up to 100,000 users chatting or interacting in the community at the same time.
/// Related callbacks: The result of creating the community is obtained through the [ZIMCommunityCreatedCallback] callback.
///
/// @param communityInfo Information for the community to be created.
/// @param config Create the relevant configuration of the community.
/// @param callback Callback for the result of creating a community.
- (void)createCommunityWithCommunityInfo:(ZIMCommunityInfo *)communityInfo
                                  config:(nullable ZIMCommunityCreateConfig *)config
                                callback:(ZIMCommunityCreatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(createCommunity(with:config:callback:));
// clang-format on

/// Dismiss a community.
///
/// Available since: 3.0.0.
/// Description: After a community is created, the community owner can dismiss it through this interface.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Caution: Only the community owner can dismiss the community.
/// Related callbacks: The result of dismissing the community is obtained through the [ZIMCommunityDismissedCallback] callback.
///
/// @param communityID The ID of the community to dismiss.
/// @param callback Callback for the result of dismissing the community.
- (void)dismissCommunityByCommunityID:(NSString *)communityID
                             callback:(ZIMCommunityDismissedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(dismissCommunity(by:callback:));
// clang-format on

/// Join a community.
///
/// Available since: 3.0.0.
/// Description: Users can join the specified community through this interface.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The result of joining the community is obtained through the [ZIMCommunityJoinedCallback] callback.
///
/// @param communityID The community ID to join.
/// @param callback Callback for the result of joining the community.
- (void)joinCommunityWithCommunityID:(NSString *)communityID
                            callback:(ZIMCommunityJoinedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(joinCommunity(with:callback:));
// clang-format on

/// Leave a community.
///
/// Available since: 3.0.0.
/// Description: After a user joins a community, they can leave through this interface.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The result of leaving the community is obtained through the [ZIMCommunityLeftCallback] callback.
///
/// @param communityID The community ID to leave.
/// @param callback Callback for the result of leaving the community.
- (void)leaveCommunityByCommunityID:(NSString *)communityID
                           callback:(ZIMCommunityLeftCallback)callback
    // clang-format off
    NS_SWIFT_NAME(leaveCommunity(by:callback:));
// clang-format on

/// Invite users into a community.
///
/// Available since: 3.0.0.
/// Description: Invite specified users to join the community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The result of the invitation is obtained through the [ZIMCommunityUsersInvitedCallback] callback.
///
/// @param userIDs The list of user IDs to invite.
/// @param communityID The target community ID.
/// @param callback Callback for the result of inviting users into the community.
- (void)inviteUsersIntoCommunityWithUserIDs:(NSArray<NSString *> *)userIDs
                                communityID:(NSString *)communityID
                                   callback:(ZIMCommunityUsersInvitedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(inviteUsersIntoCommunity(with:communityID:callback:));
// clang-format on

/// Kick members from a community.
///
/// Available since: 3.0.0.
/// Description: Remove specified users from the community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Caution: Only the community owner and administrators can call this.
/// Related callbacks: The result of kicking members is obtained through the [ZIMCommunityMembersKickedCallback] callback.
///
/// @param userIDs The list of user IDs to kick from the community.
/// @param communityID The target community ID.
/// @param callback Callback for the result of kicking members from the community.
- (void)kickCommunityMembersByUserIDs:(NSArray<NSString *> *)userIDs
                          communityID:(NSString *)communityID
                             callback:(ZIMCommunityMembersKickedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(kickCommunityMembers(by:communityID:callback:));
// clang-format on

/// Query the community list.
///
/// Available since: 3.0.0.
/// Description: Query the list of communities that the current user has joined.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The query result is obtained through the [ZIMCommunityListQueriedCallback] callback.
///
/// @param count The number of communities to query.
/// @param config Community list query configuration (optional).
/// @param callback Callback for the result of querying the community list.
- (void)queryCommunityListWithCount:(unsigned int)count
                             config:(nullable ZIMCommunityListQueryConfig *)config
                           callback:(ZIMCommunityListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryCommunityList(with:config:callback:));
// clang-format on

/// Update the community name.
///
/// Available since: 3.0.0.
/// Description: Update the name of the specified community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The update result is obtained through the [ZIMCommunityNameUpdatedCallback] callback.
///
/// @param communityName The new community name.
/// @param communityID The target community ID.
/// @param callback Callback for the result of updating the community name.
- (void)updateCommunityName:(NSString *)communityName
                communityID:(NSString *)communityID
                   callback:(ZIMCommunityNameUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateCommunityName(_:communityID:callback:));
// clang-format on

/// Update the community avatar URL.
///
/// Available since: 3.0.0.
/// Description: Update the avatar URL of the specified community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The update result is obtained through the [ZIMCommunityAvatarUrlUpdatedCallback] callback.
///
/// @param communityAvatarUrl The new community avatar URL.
/// @param communityID The target community ID.
/// @param callback Callback for the result of updating the community avatar URL.
- (void)updateCommunityAvatarUrl:(NSString *)communityAvatarUrl
                     communityID:(NSString *)communityID
                        callback:(ZIMCommunityAvatarUrlUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateCommunityAvatarUrl(_:communityID:callback:));
// clang-format on

/// Update the community notice.
///
/// Available since: 3.0.0.
/// Description: Update the notice content of the specified community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The update result is obtained through the [ZIMCommunityNoticeUpdatedCallback] callback.
///
/// @param communityNotice The new community notice content.
/// @param communityID The target community ID.
/// @param callback Callback for the result of updating the community notice.
- (void)updateCommunityNotice:(NSString *)communityNotice
                  communityID:(NSString *)communityID
                     callback:(ZIMCommunityNoticeUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateCommunityNotice(_:communityID:callback:));
// clang-format on

/// Update the community join mode.
///
/// Available since: 3.2.0 and above.
/// Description: After a community is created, the community owner and administrators can use this method to update the community join mode.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The result is obtained through the [ZIMCommunityJoinModeUpdatedCallback] callback.
///
/// @param joinMode The target join mode.
/// @param communityID The target community ID.
/// @param callback Callback for the result of updating the community join mode.
- (void)updateCommunityJoinMode:(ZIMCommunityJoinMode)joinMode
                    communityID:(NSString *)communityID
                       callback:(ZIMCommunityJoinModeUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateCommunityJoinMode(_:communityID:callback:));
// clang-format on

/// Update the message fetch count for community visitors.
///
/// Available since: 3.2.0 and above.
/// Description: Users can update the count of messages to fetch as a community visitor through this interface.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: [ZIMCommunityVisitorFetchMessageCountUpdatedCallback]
///
/// @param count The count of messages to fetch.
/// @param communityID The community ID.
/// @param callback Callback for updating the message fetch count for community visitors.
- (void)updateCommunityVisitorFetchMessageCount:(int)count
                                    communityID:(NSString *)communityID
                                       callback:
                                           (ZIMCommunityVisitorFetchMessageCountUpdatedCallback)
                                               callback
    // clang-format off
    NS_SWIFT_NAME(updateCommunityVisitorFetchMessageCount(_:communityID:callback:));
// clang-format on

/// Update the message fetch time duration for community visitors.
///
/// Available since: 3.2.0 and above.
/// Description: Users can update the time duration for fetching messages as a community visitor through this interface.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: [ZIMCommunityVisitorFetchMessageDurationUpdatedCallback]
///
/// @param duration The time duration for fetching messages, in seconds.
/// @param communityID The community ID.
/// @param callback Callback for updating the message fetch time duration for community visitors.
- (void)
    updateCommunityVisitorFetchMessageDuration:(int)duration
                                   communityID:(NSString *)communityID
                                      callback:
                                          (ZIMCommunityVisitorFetchMessageDurationUpdatedCallback)
                                              callback
    // clang-format off
    NS_SWIFT_NAME(updateCommunityVisitorFetchMessageDuration(_:communityID:callback:));
// clang-format on

/// Set community attributes.
///
/// Available since: 3.0.0.
/// Description: Set custom attributes for the specified community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The result is obtained through the [ZIMCommunityAttributesOperatedCallback] callback.
///
/// @param communityAttributes The community attributes to set, in key-value pairs.
/// @param communityID The target community ID.
/// @param callback Callback for the result of setting community attributes.
- (void)setCommunityAttributes:(NSDictionary<NSString *, NSString *> *)communityAttributes
                   communityID:(NSString *)communityID
                      callback:(ZIMCommunityAttributesOperatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(setCommunityAttributes(_:communityID:callback:));
// clang-format on

/// Delete community attributes.
///
/// Available since: 3.0.0.
/// Description: Delete custom attributes of the specified community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The deletion result is obtained through the [ZIMCommunityAttributesOperatedCallback] callback.
///
/// @param keys The list of community attribute keys to delete.
/// @param communityID The target community ID.
/// @param callback Callback for the result of deleting community attributes.
- (void)deleteCommunityAttributesByKeys:(NSArray<NSString *> *)keys
                            communityID:(NSString *)communityID
                               callback:(ZIMCommunityAttributesOperatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(deleteCommunityAttributes(by:communityID:callback:));
// clang-format on

/// Set the community notification status.
///
/// Available since: 3.0.0.
/// Description: Set the message notification status (such as Do Not Disturb) for the current user in the specified community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The result is obtained through the [ZIMCommunityNotificationStatusSetCallback] callback.
///
/// @param status The notification status to set.
/// @param communityID The target community ID.
/// @param callback Callback for the result of setting the community notification status.
- (void)setCommunityNotificationStatus:(ZIMCommunityMessageNotificationStatus)status
                           communityID:(NSString *)communityID
                              callback:(ZIMCommunityNotificationStatusSetCallback)callback
    // clang-format off
    NS_SWIFT_NAME(setCommunityNotificationStatus(_:communityID:callback:));
// clang-format on

/// Query community information.
///
/// Available since: 3.0.0.
/// Description: Query the detailed information of the specified community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The query result is obtained through the [ZIMCommunityInfoQueriedCallback] callback.
///
/// @param communityID The community ID to query information for.
/// @param callback Callback for the result of querying community information.
- (void)queryCommunityInfoByCommunityID:(NSString *)communityID
                               callback:(ZIMCommunityInfoQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryCommunityInfo(by:callback:));
// clang-format on

/// Update a community member's role.
///
/// Available since: 3.0.0.
/// Description: Update the role of the specified community member.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Caution: Only the community owner can call this.
/// Related callbacks: The update result is obtained through the [ZIMCommunityMemberRoleUpdatedCallback] callback.
///
/// @param memberRole The role value to set for the member.
/// @param forUserID The user ID of the target community member.
/// @param communityID The target community ID.
/// @param callback Callback for the result of updating the community member role.
- (void)updateCommunityMemberRole:(ZIMCommunityMemberRole)memberRole
                        forUserID:(NSString *)forUserID
                      communityID:(NSString *)communityID
                         callback:(ZIMCommunityMemberRoleUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateCommunityMemberRole(_:forUserID:communityID:callback:));
// clang-format on

/// Transfer the community owner.
///
/// Available since: 3.0.0.
/// Description: The community owner can transfer ownership to a specified user through this method.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Caution: Only the community owner can call this.
/// Related callbacks: The transfer result is obtained through the [ZIMCommunityOwnerTransferredCallback] callback.
///
/// @param toUserID The user ID of the new community owner.
/// @param communityID The target community ID.
/// @param callback Callback for the result of transferring the community owner.
- (void)transferCommunityOwnerToUserID:(NSString *)toUserID
                           communityID:(NSString *)communityID
                              callback:(ZIMCommunityOwnerTransferredCallback)callback
    // clang-format off
    NS_SWIFT_NAME(transferCommunityOwner(to:communityID:callback:));
// clang-format on

/// Query the community member list.
///
/// Available since: 3.0.0.
/// Description: Query the member list of the specified community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The query result is obtained through the [ZIMCommunityMemberListQueriedCallback] callback.
/// Caution: A maximum of 100 entries can be returned per page for the queried member list.
///
/// @param communityID The community ID to query the member list for.
/// @param count The number of members to query.
/// @param config Community member list query configuration (optional).
/// @param callback Callback for the result of querying the community member list.
- (void)queryCommunityMemberListByCommunityID:(NSString *)communityID
                                        count:(unsigned int)count
                                       config:(nullable ZIMCommunityMemberListQueryConfig *)config
                                     callback:(ZIMCommunityMemberListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryCommunityMemberList(by:count:config:callback:));
// clang-format on

/// Query specific community members' information.
///
/// Available since: 3.0.0.
/// Description: Query the member information of specific users in the specified community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The query result is obtained through the [ZIMCommunityMembersQueriedCallback] callback.
///
/// @param userIDs The list of user IDs to query information for.
/// @param communityID The target community ID.
/// @param callback Callback for the result of querying specific community members' information.
- (void)queryCommunityMembersByUserIDs:(NSArray<NSString *> *)userIDs
                           communityID:(NSString *)communityID
                              callback:(ZIMCommunityMembersQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryCommunityMembers(by:communityID:callback:));
// clang-format on

/// Enter a community as visitor.
///
/// Available since: 3.2.0.
/// Description: Users can join a specified community as a visitor through this interface.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The result of enter the community is obtained through the [ZIMCommunityAsVisitorEnteredCallback] callback.
///
/// @param communityID The community ID to enter.
/// @param callback Callback for the result of enter the community.
- (void)enterCommunityAsVisitorWithCommunityID:(NSString *)communityID
                                      callback:(ZIMCommunityAsVisitorEnteredCallback)callback
    // clang-format off
    NS_SWIFT_NAME(enterCommunityAsVisitor(with:callback:));
// clang-format on

/// Quit a community as a visitor.
///
/// Available since: 3.2.0.
/// Description: After a user enter a community as visitor, they can leave the community through this interface.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The result of leaving the community is obtained through the [ZIMCommunityAsVisitorQuitCallback] callback.
///
/// @param communityID The community ID to quit.
/// @param callback Callback for the result of quit the community.
- (void)quitCommunityAsVisitorByCommunityID:(NSString *)communityID
                                   callback:(ZIMCommunityAsVisitorQuitCallback)callback
    // clang-format off
    NS_SWIFT_NAME(quitCommunityAsVisitor(by:callback:));
// clang-format on

/// Create a community channel.
///
/// Available since: 3.0.0.
/// Description: Create a chat channel within a community. The current version only supports creating public channels.
/// Use cases: Used to distinguish different chat topics within a community, allowing community administrators to manage separately and gather users with the same interests under the same topic.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Caution: Only the community owner and community administrators can create channels in the community.
///
/// @param channelInfo Information for the community channel to be created.
/// @param config Create the relevant configuration of the community channel.
/// @param callback Callback for the result of creating a community channel.
- (void)createCommunityChannelWithChannelInfo:(ZIMCommunityChannelInfo *)channelInfo
                                       config:(nullable ZIMCommunityChannelCreateConfig *)config
                                     callback:(ZIMCommunityChannelCreatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(createCommunityChannel(with:config:callback:));
// clang-format on

/// Dismiss a community channel.
///
/// Available since: 3.0.0.
/// Description: Dismiss the specified channel in the community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The dismissal result is obtained through the [ZIMCommunityChannelDismissedCallback] callback.
///
/// @param channelID The channel ID to dismiss.
/// @param communityID The target community ID.
/// @param callback Callback for the result of dismissing the community channel.
- (void)dismissCommunityChannelByChannelID:(NSString *)channelID
                               communityID:(NSString *)communityID
                                  callback:(ZIMCommunityChannelDismissedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(dismissCommunityChannel(by:communityID:callback:));
// clang-format on

/// Update the community channel name.
///
/// Available since: 3.0.0.
/// Description: Update the name of the specified community channel.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The update result is obtained through the [ZIMCommunityChannelNameUpdatedCallback] callback.
///
/// @param channelName The new channel name.
/// @param channelID The channel ID to update the name for.
/// @param communityID The target community ID.
/// @param callback Callback for the result of updating the community channel name.
- (void)updateCommunityChannelName:(NSString *)channelName
                         channelID:(NSString *)channelID
                       communityID:(NSString *)communityID
                          callback:(ZIMCommunityChannelNameUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateCommunityChannelName(_:channelID:communityID:callback:));
// clang-format on

/// Update the community channel avatar URL.
///
/// Available since: 3.0.0.
/// Description: Update the avatar URL of the specified community channel.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The update result is obtained through the [ZIMCommunityChannelAvatarUrlUpdatedCallback] callback.
///
/// @param channelAvatarUrl The new channel avatar URL.
/// @param channelID The channel ID to update the avatar URL for.
/// @param communityID The target community ID.
/// @param callback Callback for the result of updating the community channel avatar URL.
- (void)updateCommunityChannelAvatarUrl:(NSString *)channelAvatarUrl
                              channelID:(NSString *)channelID
                            communityID:(NSString *)communityID
                               callback:(ZIMCommunityChannelAvatarUrlUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateCommunityChannelAvatarUrl(_:channelID:communityID:callback:));
// clang-format on

/// Update the community channel notice.
///
/// Available since: 3.0.0.
/// Description: Update the notice content of the specified community channel.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The update result is obtained through the [ZIMCommunityChannelNoticeUpdatedCallback] callback.
///
/// @param channelNotice The new channel notice content.
/// @param channelID The channel ID to update the notice for.
/// @param communityID The target community ID.
/// @param callback Callback for the result of updating the community channel notice.
- (void)updateCommunityChannelNotice:(NSString *)channelNotice
                           channelID:(NSString *)channelID
                         communityID:(NSString *)communityID
                            callback:(ZIMCommunityChannelNoticeUpdatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(updateCommunityChannelNotice(_:channelID:communityID:callback:));
// clang-format on

/// Set community channel attributes.
///
/// Available since: 3.0.0.
/// Description: Set custom attributes for the specified community channel.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The result is obtained through the [ZIMCommunityChannelAttributesOperatedCallback] callback.
///
/// @param channelAttributes The channel attributes to set, in key-value pairs.
/// @param channelID The target channel ID.
/// @param communityID The target community ID.
/// @param callback Callback for the result of setting community channel attributes.
- (void)setCommunityChannelAttributes:(NSDictionary<NSString *, NSString *> *)channelAttributes
                            channelID:(NSString *)channelID
                          communityID:(NSString *)communityID
                             callback:(ZIMCommunityChannelAttributesOperatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(setCommunityChannelAttributes(_:channelID:communityID:callback:));
// clang-format on

/// Delete community channel attributes.
///
/// Available since: 3.0.0.
/// Description: Delete custom attributes of the specified community channel.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The deletion result is obtained through the [ZIMCommunityChannelAttributesOperatedCallback] callback.
///
/// @param keys The list of channel attribute keys to delete.
/// @param channelID The target channel ID.
/// @param communityID The target community ID.
/// @param callback Callback for the result of deleting community channel attributes.
- (void)deleteCommunityChannelAttributesByKeys:(NSArray<NSString *> *)keys
                                     channelID:(NSString *)channelID
                                   communityID:(NSString *)communityID
                                      callback:
                                          (ZIMCommunityChannelAttributesOperatedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(deleteCommunityChannelAttributes(by:channelID:communityID:callback:));
// clang-format on

/// Query community channel information.
///
/// Available since: 3.0.0.
/// Description: Query the detailed information of multiple channels in the specified community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The query result is obtained through the [ZIMCommunityChannelsInfoQueriedCallback] callback.
///
/// @param channelIDs The list of channel IDs to query information for.
/// @param communityID The target community ID.
/// @param callback Callback for the result of querying community channel information.
- (void)queryCommunityChannelsInfoByChannelIDs:(NSArray<NSString *> *)channelIDs
                                   communityID:(NSString *)communityID
                                      callback:(ZIMCommunityChannelsInfoQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryCommunityChannelsInfo(by:communityID:callback:));
// clang-format on

/// Query the community channel list.
///
/// Available since: 3.0.0.
/// Description: Query the channel list of the specified community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The query result is obtained through the [ZIMCommunityChannelListQueriedCallback] callback.
///
/// @param communityID The community ID to query the channel list for.
/// @param count The number of channels to query.
/// @param config Community channel list query configuration (optional).
/// @param callback Callback for the result of querying the community channel list.
- (void)queryCommunityChannelListByCommunityID:(NSString *)communityID
                                         count:(unsigned int)count
                                        config:(nullable ZIMCommunityChannelListQueryConfig *)config
                                      callback:(ZIMCommunityChannelListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryCommunityChannelList(by:count:config:callback:));
// clang-format on

/// Mute community channels.
///
/// Available since: 3.0.0.
/// Description: Mute or unmute channels in the specified community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The operation result is obtained through the [ZIMCommunityChannelsMutedCallback] callback.
///
/// @param isMute Whether to mute. true means mute, false means unmute.
/// @param channelIDs The list of channel IDs to mute/unmute.
/// @param communityID The target community ID.
/// @param config Community channel mute configuration (optional).
/// @param callback Callback for the result of muting community channels.
- (void)muteCommunityChannels:(BOOL)isMute
                   channelIDs:(NSArray<NSString *> *)channelIDs
                  communityID:(NSString *)communityID
                       config:(nullable ZIMCommunityChannelMuteConfig *)config
                     callback:(ZIMCommunityChannelsMutedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(muteCommunityChannels(_:channelIDs:communityID:config:callback:));
// clang-format on

/// Mute community members.
///
/// Available since: 3.0.0.
/// Description: Mute or unmute members in the specified community.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Caution: Only the community owner and administrators can call this.
/// Related callbacks: The operation result is obtained through the [ZIMCommunityMembersMutedCallback] callback.
///
/// @param isMute Whether to mute. true means mute, false means unmute.
/// @param userIDs The list of user IDs to mute/unmute.
/// @param communityID The target community ID.
/// @param config Community member mute configuration (optional).
/// @param callback Callback for the result of muting community members.
- (void)muteCommunityMembers:(BOOL)isMute
                     userIDs:(NSArray<NSString *> *)userIDs
                 communityID:(NSString *)communityID
                      config:(nullable ZIMCommunityMemberMuteConfig *)config
                    callback:(ZIMCommunityMembersMutedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(muteCommunityMembers(_:userIDs:communityID:config:callback:));
// clang-format on

/// Send an application to join the community.
///
/// Available since: 3.2.0 and above.
/// Description: When a community's joinMode is Auth, users can send an application to join the community through this method.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The result is obtained through the [ZIMCommunityJoinApplicationSentCallback] callback.
///
/// @param communityID The community ID to apply to join.
/// @param config Community join application configuration.
/// @param callback Callback for the result of sending the community join application.
- (void)sendCommunityJoinApplicationToCommunityID:(NSString *)communityID
                                           config:(ZIMCommunityJoinApplicationSendConfig *)config
                                         callback:(ZIMCommunityJoinApplicationSentCallback)callback
    // clang-format off
    NS_SWIFT_NAME(sendCommunityJoinApplication(to:config:callback:));
// clang-format on

/// Query the self community application list.
///
/// Available since: 3.2.0 and above.
/// Description: Query the community join applications submitted by the current user in all communities from the server page by page, returning from the newest to the oldest by application ID (applyID). The application list is not persisted locally.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in, and the network must be connected.
/// Caution: The nextFlag is the pagination anchor (the applyID of the last application in the previous page). Pass 0 to the config's nextFlag to query from the latest page, and pass the nextFlag returned by the previous page callback to query the next page. The nextFlag returned by the callback being 0 means the list has been fully pulled.
/// Related callbacks: The result is obtained through the [ZIMCommunitySelfApplicationListQueriedCallback] callback.
///
/// @param count The number of applications to query at one time. It is advised to be no more than 30.
/// @param config Self community application list query configuration.
/// @param callback Callback for the result of querying the community application list.
- (void)
    queryCommunitySelfApplicationListWithCount:(unsigned int)count
                                        config:
                                            (nullable ZIMCommunitySelfApplicationListQueryConfig *)
                                                config
                                      callback:
                                          (ZIMCommunitySelfApplicationListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryCommunitySelfApplicationList(with:config:callback:));
// clang-format on

/// Cancel the community join application.
///
/// Available since: 3.2.0 and above.
/// Description: Cancel the community join application submitted by the current user that is still awaiting response.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The result is obtained through the [ZIMCommunityJoinApplicationCancelledCallback] callback.
///
/// @param applyID The unique ID of the community application to cancel.
/// @param communityID The target community ID.
/// @param config Configuration for canceling the community join application.
/// @param callback Callback for the result of canceling the community join application.
- (void)cancelCommunityJoinApplicationWithApplyID:(long long)applyID
                                      communityID:(NSString *)communityID
                                           config:(ZIMCommunityJoinApplicationCancelConfig *)config
                                         callback:
                                             (ZIMCommunityJoinApplicationCancelledCallback)callback
    // clang-format off
    NS_SWIFT_NAME(cancelCommunityJoinApplication(with:communityID:config:callback:));
// clang-format on

/// Accept an application to join the community.
///
/// Available since: 3.2.0 and above.
/// Description: The community owner and administrators can use this method to accept the community join application submitted by the specified user that is still awaiting response.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The result is obtained through the [ZIMCommunityJoinApplicationAcceptedCallback] callback.
///
/// @param userID The ID of the user who submitted the application.
/// @param communityID The target community ID.
/// @param applyID The unique ID of the community application to accept.
/// @param config Configuration for accepting the community join application.
/// @param callback Callback for the result of accepting the community join application.
- (void)acceptCommunityJoinApplicationFromUserID:(NSString *)userID
                                     communityID:(NSString *)communityID
                                         applyID:(long long)applyID
                                          config:(ZIMCommunityJoinApplicationAcceptConfig *)config
                                        callback:
                                            (ZIMCommunityJoinApplicationAcceptedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(acceptCommunityJoinApplication(from:communityID:applyID:config:callback:));
// clang-format on

/// Reject an application to join the community.
///
/// Available since: 3.2.0 and above.
/// Description: The community owner and administrators can use this method to reject the community join application submitted by the specified user that is still awaiting response.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in.
/// Related callbacks: The result is obtained through the [ZIMCommunityJoinApplicationRejectedCallback] callback.
///
/// @param userID The ID of the user who submitted the application.
/// @param communityID The target community ID.
/// @param applyID The unique ID of the community application to reject.
/// @param config Configuration for rejecting the community join application.
/// @param callback Callback for the result of rejecting the community join application.
- (void)rejectCommunityJoinApplicationFromUserID:(NSString *)userID
                                     communityID:(NSString *)communityID
                                         applyID:(long long)applyID
                                          config:(ZIMCommunityJoinApplicationRejectConfig *)config
                                        callback:
                                            (ZIMCommunityJoinApplicationRejectedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(rejectCommunityJoinApplication(from:communityID:applyID:config:callback:));
// clang-format on

/// Query the community application list.
///
/// Available since: 3.2.0 and above.
/// Description: The community owner and administrators can use this method to query the community join applications under the specified community from the server page by page (including pending and processed applications), returning from the newest to the oldest.
/// When to call: Can be called after creating a ZIM instance via [createWithAppConfig:] and logging in, and the network must be connected.
/// Caution: Pass 0 to the config's nextFlag to query from the latest page, and pass the nextFlag returned by the previous page callback to query the next page. The nextFlag returned by the callback being 0 means the list has been fully pulled.
/// Related callbacks: The result is obtained through the [ZIMCommunityApplicationListQueriedCallback] callback.
///
/// @param communityID The target community ID.
/// @param count The number of applications to query at one time. It is advised to be no more than 30.
/// @param config Community application list query configuration.
/// @param callback Callback for the result of querying the community application list.
- (void)
    queryCommunityApplicationListByCommunityID:(NSString *)communityID
                                         count:(unsigned int)count
                                        config:(nullable ZIMCommunityApplicationListQueryConfig *)
                                                   config
                                      callback:(ZIMCommunityApplicationListQueriedCallback)callback
    // clang-format off
    NS_SWIFT_NAME(queryCommunityApplicationList(by:count:config:callback:));
// clang-format on

@end

NS_ASSUME_NONNULL_END
