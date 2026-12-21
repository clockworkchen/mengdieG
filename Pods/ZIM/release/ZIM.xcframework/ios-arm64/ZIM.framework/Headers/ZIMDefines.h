//
//
//  ZIMDefines.h
//  ZIM
//
//  Copyright © 2021 Zego. All rights reserved.
//

#import "ZIMErrorCode.h"
#import <Foundation/Foundation.h>

#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#elif TARGET_OS_OSX
#import <AppKit/AppKit.h>
#endif

NS_ASSUME_NONNULL_BEGIN

/// Connection state.
typedef NS_ENUM(NSInteger, ZIMConnectionState) {
    /// Unconnected state, enter this state before logging in and after logging out.
    ZIMConnectionStateDisconnected = 0,
    /// The state that the connection is being requested. It will enter this state after successful execution login function.
    ZIMConnectionStateConnecting = 1,
    /// The state that is successfully connected.
    ZIMConnectionStateConnected = 2,
    /// The connection is being reconnected.
    ZIMConnectionStateReconnecting = 3
};

/// The event that caused the connection status to change.
typedef NS_ENUM(NSInteger, ZIMConnectionEvent) {
    /// Success.
    ZIMConnectionEventSuccess = 0,
    /// The user actively logs in.
    ZIMConnectionEventActiveLogin = 1,
    /// Connection timed out.
    ZIMConnectionEventLoginTimeout = 2,
    /// The network connection is temporarily interrupted.
    ZIMConnectionEventLoginInterrupted = 3,
    /// Being kicked out.
    ZIMConnectionEventKickedOut = 4,
    /// Detail description: Disconnected due to expired login token.
    ZIMConnectionEventTokenExpired = 5,
    /// The user account was unregistered.
    ZIMConnectionEventUnregistered = 6
};

/// conversation changed event.
typedef NS_ENUM(NSInteger, ZIMConversationEvent) {
    /// A new conversation was added.
    ZIMConversationEventAdded = 0,
    /// The conversation was updated.
    ZIMConversationEventUpdated = 1,
    /// The conversation was disabled.
    ZIMConversationEventDisabled = 2,
    /// The conversation was deleted.
    ZIMConversationEventDeleted = 3
};

/// Conversation list change action.
typedef NS_ENUM(NSInteger, ZIMConversationListChangeAction) {
    /// A conversation was added to the list.
    ZIMConversationListChangeActionAdded = 0,
    /// A conversation was deleted from the list.
    ZIMConversationListChangeActionDeleted = 1,
    /// A conversation in the list was updated.
    ZIMConversationListChangeActionUpdated = 2
};

/// Enumeration of conversation notification status.
typedef NS_ENUM(NSInteger, ZIMConversationNotificationStatus) {
    /// Message notifications are enabled.
    ZIMConversationNotificationStatusNotify = 1,
    /// Do not disturb mode is enabled.
    ZIMConversationNotificationStatusDoNotDisturb = 2
};

/// Conversation type.
typedef NS_ENUM(NSInteger, ZIMConversationType) {
    /// Unknown conversation type.
    ZIMConversationTypeUnknown = -1,
    /// Conversation type peer.
    ZIMConversationTypePeer = 0,
    /// Conversation type room.
    ZIMConversationTypeRoom = 1,
    /// Conversation type group.
    ZIMConversationTypeGroup = 2,
    /// Community channel conversation type.
    ZIMConversationTypeCommunityChannel = 3
};

/// Identifies the SDK's state in syncing conversation list from server.
typedef NS_ENUM(NSInteger, ZIMConversationSyncState) {
    /// Conversation list synchronization start status
    ZIMConversationSyncStateStarted = 0,
    /// Conversation list synchronization completion status
    ZIMConversationSyncStateFinished = 1,
    /// The synchronization of the conversation list failed. The synchronization failure may be caused by network reasons.
    ZIMConversationSyncStateFailed = 2
};

/// When a user queries the session list, it serves as a filter item for the top session of the query.
typedef NS_ENUM(NSInteger, ZIMConversationPinnedFilter) {
    /// Both pinned and unpinned conversations can be queried.
    ZIMConversationPinnedFilterAll = 0,
    /// Only pinned conversations can be queried.
    ZIMConversationPinnedFilterOnlyPinned = 1,
    /// Only unpinned conversations can be queried.
    ZIMConversationPinnedFilterOnlyUnpinned = 2
};

/// Conversational search mode.
typedef NS_ENUM(NSInteger, ZIMConversationSearchMode) {
    /// Query the corresponding conversation by searching for messages that meet the criteria.
    ZIMConversationSearchModeMatchMessage = 0,
    /// Query the corresponding conversation by searching for the conversation name.
    ZIMConversationSearchModeMatchConversationName = 1
};

/// Media file type
typedef NS_ENUM(NSInteger, ZIMMediaFileType) {
    /// Original file type, suitable for original images, audio files, and video files. After calling [downloadMediaFileWithMessage:fileType:config:progress:callback:], the SDK will update the fileLocalPath property in ZIMFileMessage.
    ZIMMediaFileTypeOriginalFile = 1,
    /// Large image type. After calling [downloadMediaFileWithMessage:fileType:config:progress:callback:], the SDK will update the largeImageLocalPath property in [ZIMImageMessage *].
    ZIMMediaFileTypeLargeImage = 2,
    /// Image thumbnail type. After calling [downloadMediaFileWithMessage:fileType:config:progress:callback:], the SDK will update the thumbnailLocalPath property in [ZIMImageMessage *].
    ZIMMediaFileTypeThumbnail = 3,
    /// The type of the first frame of the video. After calling [downloadMediaFileWithMessage:fileType:config:progress:callback:], the SDK will update the videoFirstFrameLocalPath property in [ZIMVideoMessage *].
    ZIMMediaFileTypeVideoFirstFrame = 4
};

/// the direction of the message.
typedef NS_ENUM(NSInteger, ZIMMessageDirection) {
    /// The message was sent by the local user.
    ZIMMessageDirectionSend = 0,
    /// The message was received by the local user.
    ZIMMessageDirectionReceive = 1
};

/// Message order.
typedef NS_ENUM(NSInteger, ZIMMessageOrder) {
    /// Represents message list in descending order (message list order is from new to old).
    ZIMMessageOrderDescending = 0,
    /// Represents message list in ascending order (message list order is from old to new).
    ZIMMessageOrderAscending = 1
};

/// The priority of the message.
typedef NS_ENUM(NSInteger, ZIMMessagePriority) {
    /// Low priority.
    ZIMMessagePriorityLow = 1,
    /// Medium priority.
    ZIMMessagePriorityMedium = 2,
    /// High priority.
    ZIMMessagePriorityHigh = 3
};

/// .
typedef NS_ENUM(NSInteger, ZIMMessageQueryMode) {
    /// General mode. In this mode, the SDK automatically determines whether it needs to request merged message data from the server. This mode is recommended for most common scenarios.
    ZIMMessageQueryModeGeneral = 0,
    /// Server-priority query mode.
    ZIMMessageQueryModePreferServer = 1,
    /// Local-messages-only query mode.
    ZIMMessageQueryModeOnlyLocal = 2
};

/// The status of the receipt
typedef NS_ENUM(NSInteger, ZIMMessageReceiptStatus) {
    /// Unknown receipt status.
    ZIMMessageReceiptStatusUnknown = -1,
    /// Not a receipt.
    ZIMMessageReceiptStatusNone = 0,
    /// Receipt in progress.
    ZIMMessageReceiptStatusProcessing = 1,
    /// Receipt completed.
    ZIMMessageReceiptStatusDone = 2,
    /// Receipt has expired.
    ZIMMessageReceiptStatusExpired = 3,
    /// Receipt failed.
    ZIMMessageReceiptStatusFailed = 4,
    /// Receipt delivered.
    ZIMMessageReceiptStatusDelivered = 5
};

/// Filter type for the message receipt member list.
typedef NS_ENUM(NSInteger, ZIMMessageReceiptFilterType) {
    /// Read members.
    ZIMMessageReceiptFilterTypeRead = 0,
    /// Unread members.
    ZIMMessageReceiptFilterTypeUnread = 1,
    /// Delivered members.
    ZIMMessageReceiptFilterTypeDelivered = 2
};

/// Message revoke status
typedef NS_ENUM(NSInteger, ZIMMessageRevokeStatus) {
    /// Unknown revoke status.
    ZIMMessageRevokeStatusUnknown = -1,
    /// The message was revoked by the sender.
    ZIMMessageRevokeStatusSelfRevoke = 0,
    /// The message was revoked by the system.
    ZIMMessageRevokeStatusSystemRevoke = 1,
    /// The message was revoked via the server API.
    ZIMMessageRevokeStatusServerApiRevoke = 2,
    /// The message was revoked by a group administrator.
    ZIMMessageRevokeStatusGroupAdminRevoke = 3,
    /// The message was revoked by the group owner.
    ZIMMessageRevokeStatusGroupOwnerRevoke = 4,
    /// Revoked for audit reject.
    ZIMMessageRevokeStatusAuditRejectRevoke = 5
};

/// The status of the message being sent.
typedef NS_ENUM(NSInteger, ZIMMessageSentStatus) {
    /// The message is being sent.
    ZIMMessageSentStatusSending = 0,
    /// The message was sent successfully.
    ZIMMessageSentStatusSendSuccess = 1,
    /// The message failed to send.
    ZIMMessageSentStatusSendFailed = 2
};

/// The type of the message.
typedef NS_ENUM(NSInteger, ZIMMessageType) {
    /// Unknown message.
    ZIMMessageTypeUnknown = 0,
    /// Normal text message.
    ZIMMessageTypeText = 1,
    /// Custom binary message.
    ZIMMessageTypeCommand = 2,
    /// Multiple messages can be used to send multiple messages of text, rich media files, and custom messages.
    ZIMMessageTypeMultiple = 10,
    /// Image message.
    ZIMMessageTypeImage = 11,
    /// File message.
    ZIMMessageTypeFile = 12,
    /// Audio message.
    ZIMMessageTypeAudio = 13,
    /// Video message.
    ZIMMessageTypeVideo = 14,
    /// Barrage message.
    ZIMMessageTypeBarrage = 20,
    /// Reovked message.
    ZIMMessageTypeRevoke = 31,
    /// Tips message.
    ZIMMessageTypeTips = 32,
    /// Combined message.
    ZIMMessageTypeCombine = 100,
    /// Custom message.
    ZIMMessageTypeCustom = 200
};

/// The type of the revoke message.
typedef NS_ENUM(NSInteger, ZIMRevokeType) {
    /// Unknown revoke type.
    ZIMRevokeTypeUnknown = -1,
    /// Two-way revoke: the message is deleted for both sender and recipient.
    ZIMRevokeTypeTwoWay = 0,
    /// One-way revoke: the message is deleted for the sender only.
    ZIMRevokeTypeOneWay = 1
};

/// Event of tips message.
typedef NS_ENUM(NSInteger, ZIMTipsMessageEvent) {
    /// Unknown tips message event.
    ZIMTipsMessageEventUnknown = 0,
    /// The group was created.
    ZIMTipsMessageEventGroupCreated = 1,
    /// The group was dismissed.
    ZIMTipsMessageEventGroupDismissed = 2,
    /// A member joined the group.
    ZIMTipsMessageEventGroupJoined = 3,
    /// A member was invited to join the group.
    ZIMTipsMessageEventGroupInvited = 4,
    /// A member left the group.
    ZIMTipsMessageEventGroupLeft = 5,
    /// A member was kicked out of the group.
    ZIMTipsMessageEventGroupKickedOut = 6,
    /// The group information was changed.
    ZIMTipsMessageEventGroupInfoChanged = 7,
    /// The group member information was changed.
    ZIMTipsMessageEventGroupMemberInfoChanged = 8,
    /// A group message was pinned.
    ZIMTipsMessageEventGroupMessagePinned = 9,
    /// The community was created.
    ZIMTipsMessageEventCommunityCreated = 101,
    /// A member joined the community.
    ZIMTipsMessageEventCommunityJoined = 103,
    /// A member was invited to join the community.
    ZIMTipsMessageEventCommunityInvited = 104,
    /// A community channel was created.
    ZIMTipsMessageEventCommunityChannelCreated = 151,
    /// A message in a community channel was pinned or unpinned (see changeInfo.isPinned).
    ZIMTipsMessageEventCommunityChannelMessagePinned = 159
};

/// Type of additional information for tips messages.
typedef NS_ENUM(NSInteger, ZIMTipsMessageChangeInfoType) {
    /// Unknown change info type.
    ZIMTipsMessageChangeInfoTypeUnknown = 0,
    /// Group name, group avatar, and group notice have multiple changes.
    ZIMTipsMessageChangeInfoTypeGroupDataChanged = 1,
    /// Group notice change event.
    ZIMTipsMessageChangeInfoTypeGroupNoticeChanged = 2,
    /// Group name change event.
    ZIMTipsMessageChangeInfoTypeGroupNameChanged = 3,
    /// Group avatar change event.
    ZIMTipsMessageChangeInfoTypeGroupAvatarUrlChanged = 4,
    /// Group mute info change event.
    ZIMTipsMessageChangeInfoTypeGroupMuteChanged = 5,
    /// Group owner transfer event.
    ZIMTipsMessageChangeInfoTypeGroupOwnerTransferred = 10,
    /// Group member role change event.
    ZIMTipsMessageChangeInfoTypeGroupMemberRoleChanged = 11,
    /// The group member mute status changed.
    ZIMTipsMessageChangeInfoTypeGroupMemberMuteChanged = 12,
    /// Group messages are pinned or unpinned event.
    ZIMTipsMessageChangeInfoTypeGroupMessagePinInfoChanged = 21,
    /// A community channel message is pinned or unpinned event (isPinned tells them apart).
    ZIMTipsMessageChangeInfoTypeCommunityChannelMessagePinInfoChanged = 171
};

/// The type of the revoke message.
typedef NS_ENUM(NSInteger, ZIMMessageMentionedType) {
    /// Unknown mention type.
    ZIMMessageMentionedTypeUnknown = 0,
    /// mention me
    ZIMMessageMentionedTypeMentionMe = 1,
    /// mention all user
    ZIMMessageMentionedTypeMentionAll = 2,
    /// mention all user and mention me
    ZIMMessageMentionedTypeMentionAllAndMe = 3
};

/// Message deleted type
typedef NS_ENUM(NSInteger, ZIMMessageDeleteType) {
    /// User-initiated message deletion event.
    ZIMMessageDeleteTypeMessageListDeleted = 0,
    /// User-initiated event for deleting all messages in a conversation.
    ZIMMessageDeleteTypeConversationAllMessagesDeleted = 1,
    /// User-initiated event for deleting all messages across all conversations.
    ZIMMessageDeleteTypeAllConversationMessagesDeleted = 2,
    /// Message deletion event triggered by scheduled message self-destruction.
    ZIMMessageDeleteTypeMessagesDestructed = 3
};

/// The state of the source message to be replied.
typedef NS_ENUM(NSInteger, ZIMMessageRepliedInfoState) {
    /// normal state.
    ZIMMessageRepliedInfoStateNormal = 0,
    /// deleted state.
    ZIMMessageRepliedInfoStateDeleted = 1,
    /// Not found. The original message may have expired on the server or is not visible to the current user.
    ZIMMessageRepliedInfoStateNotFound = 2
};

/// Enumeration of message pinned status.
typedef NS_ENUM(NSInteger, ZIMMessagePinStatus) {
    /// The message is not pinned.
    ZIMMessagePinStatusNotPinned = 0,
    /// The message is pinned.
    ZIMMessagePinStatusPinned = 1,
    /// The message pin status was updated.
    ZIMMessagePinStatusUpdated = 2
};

/// User operation action for message reactions.
typedef NS_ENUM(NSInteger, ZIMMessageReactionUserChangeAction) {
    /// Add message reaction.
    ZIMMessageReactionUserChangeActionAdded = 0,
    /// Delete message reaction.
    ZIMMessageReactionUserChangeActionDeleted = 1
};

/// The event that caused the room connection status to change.
typedef NS_ENUM(NSInteger, ZIMRoomEvent) {
    /// Success.
    ZIMRoomEventSuccess = 0,
    /// The network in the room is temporarily interrupted.
    ZIMRoomEventNetworkInterrupted = 1,
    /// The network in the room is disconnected.
    ZIMRoomEventNetworkDisconnected = 2,
    /// The room not exist.
    ZIMRoomEventRoomNotExist = 3,
    /// The user actively creates a room.
    ZIMRoomEventActiveCreate = 4,
    /// Failed to create room.
    ZIMRoomEventCreateFailed = 5,
    /// The user starts to enter the room.
    ZIMRoomEventActiveEnter = 6,
    /// user failed to enter the room.
    ZIMRoomEventEnterFailed = 7,
    /// user was kicked out of the room.
    ZIMRoomEventKickedOut = 8,
    /// The connection to the room timed out.
    ZIMRoomEventConnectTimeout = 9,
    /// Multi-device logins into the same room will result in the user being kicked out of the room.
    ZIMRoomEventKickedOutByOtherDevice = 10,
    /// Switch room.
    ZIMRoomEventActiveSwitch = 11,
    /// Switch room failed.
    ZIMRoomEventSwitchFailed = 12
};

/// Used to indicate the user's connection status to the room.
typedef NS_ENUM(NSInteger, ZIMRoomState) {
    /// Indicates that the connection to the room is interrupted, and the [createRoom:callback:], [joinRoom:callback:], and [enterRoom:config:callback:] fails. If the network is disconnected for a long time, the heartbeat of the room times out, the background notifies the user that he has been kicked out of the room, or the logout will throw this status.
    ZIMRoomStateDisconnected = 0,
    /// connecting indicates that the connection between a room and a room is in the connecting state. When the create, join, or enter room connection is not returned, this state is thrown when the network is disconnected.
    ZIMRoomStateConnecting = 1,
    /// connected indicates that the device is properly connected to the room. If create, join, or enter room succeeds, the state will be thrown if the network is disconnected and the room heartbeat does not time out.
    ZIMRoomStateConnected = 2
};

/// Room attributes update action.
typedef NS_ENUM(NSInteger, ZIMRoomAttributesUpdateAction) {
    /// Set action.
    ZIMRoomAttributesUpdateActionSet = 0,
    /// Delete the room attributes.
    ZIMRoomAttributesUpdateActionDelete = 1
};

/// The action type for room member attribute updates.
typedef NS_ENUM(NSInteger, ZIMRoomMemberAttributesUpdateAction) {
    /// Set the room member attributes.
    ZIMRoomMemberAttributesUpdateActionSet = 0
};

/// group status.
typedef NS_ENUM(NSInteger, ZIMGroupState) {
    /// The local user has left the group.
    ZIMGroupStateQuit = 0,
    /// The local user has entered the group.
    ZIMGroupStateEnter = 1
};

/// Group events.
typedef NS_ENUM(NSInteger, ZIMGroupEvent) {
    /// Unknown event.
    ZIMGroupEventUnknown = -1,
    /// The group was created.
    ZIMGroupEventCreated = 1,
    /// The group was dismissed.
    ZIMGroupEventDismissed = 2,
    /// A member joined the group.
    ZIMGroupEventJoined = 3,
    /// A member was invited to join the group.
    ZIMGroupEventInvited = 4,
    /// A member left the group.
    ZIMGroupEventLeft = 5,
    /// A member was kicked out of the group.
    ZIMGroupEventKickedOut = 6
};

/// Group member events.
typedef NS_ENUM(NSInteger, ZIMGroupMemberEvent) {
    /// Unknown event.
    ZIMGroupMemberEventUnknown = -1,
    /// A member joined the group.
    ZIMGroupMemberEventJoined = 1,
    /// A member left the group.
    ZIMGroupMemberEventLeft = 2,
    /// A member was kicked out of the group.
    ZIMGroupMemberEventKickedOut = 4,
    /// A member was invited to join the group.
    ZIMGroupMemberEventInvited = 5
};

/// group membership status.
typedef NS_ENUM(NSInteger, ZIMGroupMemberState) {
    /// The member has left the group.
    ZIMGroupMemberStateQuit = 0,
    /// The member has entered the group.
    ZIMGroupMemberStateEnter = 1
};

/// Enumeration of group notification status.
typedef NS_ENUM(NSInteger, ZIMGroupMessageNotificationStatus) {
    /// Message notifications are enabled.
    ZIMGroupMessageNotificationStatusNotify = 1,
    /// Do not disturb mode is enabled.
    ZIMGroupMessageNotificationStatusDoNotDisturb = 2
};

/// Group attributes update action.
typedef NS_ENUM(NSInteger, ZIMGroupAttributesUpdateAction) {
    /// Set action.
    ZIMGroupAttributesUpdateActionSet = 0,
    /// Delete the group attributes.
    ZIMGroupAttributesUpdateActionDelete = 1
};

/// Group mute mode.
typedef NS_ENUM(NSInteger, ZIMGroupMuteMode) {
    /// Unmute.
    ZIMGroupMuteModeNone = 0,
    /// Group normal members mute mode.
    ZIMGroupMuteModeNormal = 1,
    /// Group all members mute mode.
    ZIMGroupMuteModeAll = 2,
    /// Customize group mute mode
    ZIMGroupMuteModeCustom = 3
};

/// Verification mode for joining the group.
typedef NS_ENUM(NSInteger, ZIMGroupJoinMode) {
    /// Anyone can join the group directly.
    ZIMGroupJoinModeAny = 0,
    /// Requires group owner or administrator approval.
    ZIMGroupJoinModeAuth = 1,
    /// Joining the group is prohibited.
    ZIMGroupJoinModeForbid = 2
};

/// Verification mode for invite to the group.
typedef NS_ENUM(NSInteger, ZIMGroupInviteMode) {
    /// Everyone in the group can invite.
    ZIMGroupInviteModeAny = 0,
    /// Only group owners or administrators can invite.
    ZIMGroupInviteModeAdmin = 1
};

/// Verification mode for being invited to the group.
typedef NS_ENUM(NSInteger, ZIMGroupBeInviteMode) {
    /// The invitees enter the group directly.
    ZIMGroupBeInviteModeNone = 0,
    /// The invitee's consent is required to join the group.
    ZIMGroupBeInviteModeAuth = 1
};

/// Group enter type.
typedef NS_ENUM(NSInteger, ZIMGroupEnterType) {
    /// Unknown enter type.
    ZIMGroupEnterTypeUnknown = 0,
    /// The user created the group.
    ZIMGroupEnterTypeCreated = 1,
    /// The user joined the group via an application.
    ZIMGroupEnterTypeJoinApply = 2,
    /// The user actively joined the group.
    ZIMGroupEnterTypeJoined = 3,
    /// The user was invited to join the group.
    ZIMGroupEnterTypeInvited = 4,
    /// The user joined the group via invitation application.
    ZIMGroupEnterTypeInviteApply = 5
};

/// Group application type.
typedef NS_ENUM(NSInteger, ZIMGroupApplicationType) {
    /// Unknown group application type.
    ZIMGroupApplicationTypeUnknown = -1,
    /// None.
    ZIMGroupApplicationTypeNone = 0,
    /// Join type.
    ZIMGroupApplicationTypeJoin = 1,
    /// Invite type.
    ZIMGroupApplicationTypeInvite = 2,
    /// Be invite type.
    ZIMGroupApplicationTypeBeInvite = 3
};

/// Group application state.
typedef NS_ENUM(NSInteger, ZIMGroupApplicationState) {
    /// Unknown group application state.
    ZIMGroupApplicationStateUnknown = -1,
    /// Awaiting response.
    ZIMGroupApplicationStateWaiting = 1,
    /// Accepted.
    ZIMGroupApplicationStateAccepted = 2,
    /// Rejected.
    ZIMGroupApplicationStateRejected = 3,
    /// Expired.
    ZIMGroupApplicationStateExpired = 4,
    /// Disabled
    ZIMGroupApplicationStateDisabled = 5
};

/// Group  application list update action.
typedef NS_ENUM(NSInteger, ZIMGroupApplicationListChangeAction) {
    /// Add action.
    ZIMGroupApplicationListChangeActionAdded = 0
};

/// Group member role
typedef int ZIMGroupMemberRole;
#define ZIMGroupMemberRoleOwner 1
#define ZIMGroupMemberRoleAdmin 2
#define ZIMGroupMemberRoleMember 3

/// The flag type for group data fields.
typedef int ZIMGroupDataFlag;
#define ZIMGroupDataFlagName 1
#define ZIMGroupDataFlagNotice 2
#define ZIMGroupDataFlagAvatarUrl 4

/// Call invitation mode.
typedef NS_ENUM(NSInteger, ZIMCallInvitationMode) {
    /// Unknown type, as a guaranteed enumeration value.
    ZIMCallInvitationModeUnknown = -1,
    /// general.
    ZIMCallInvitationModeGeneral = 0,
    /// advanced
    ZIMCallInvitationModeAdvanced = 1
};

/// call status.
typedef NS_ENUM(NSInteger, ZIMCallState) {
    /// Unknown call state.
    ZIMCallStateUnknown = -1,
    /// The call has started.
    ZIMCallStateStarted = 1,
    /// The call has ended.
    ZIMCallStateEnded = 2
};

/// Call user status.
typedef NS_ENUM(NSInteger, ZIMCallUserState) {
    /// unknown
    ZIMCallUserStateUnknown = -1,
    /// inviting.
    ZIMCallUserStateInviting = 0,
    /// accepted.
    ZIMCallUserStateAccepted = 1,
    /// rejected.
    ZIMCallUserStateRejected = 2,
    /// cancelled.
    ZIMCallUserStateCancelled = 3,
    /// received.
    ZIMCallUserStateReceived = 5,
    /// timeout.
    ZIMCallUserStateTimeout = 6,
    /// quit.
    ZIMCallUserStateQuit = 7,
    /// ended.
    ZIMCallUserStateEnded = 8,
    /// Not received.
    ZIMCallUserStateNotYetReceived = 9,
    /// Be cancelled.
    ZIMCallUserStateBeCancelled = 10
};

/// User type.
typedef NS_ENUM(NSInteger, ZIMUserInfoType) {
    /// Basic user type.
    ZIMUserInfoTypeBasicUser = 1,
    /// Room member type.
    ZIMUserInfoTypeRoomMember = 2,
    /// Group member type.
    ZIMUserInfoTypeGroupMember = 3,
    /// Group member brief info type.
    ZIMUserInfoTypeGroupSimpleMember = 4,
    /// Friend type.
    ZIMUserInfoTypeFriend = 5,
    /// Community member type.
    ZIMUserInfoTypeCommunityMember = 6,
    /// Community member brief info type.
    ZIMUserInfoTypeCommunitySimpleMember = 7
};

/// friend list update action.
typedef NS_ENUM(NSInteger, ZIMFriendListChangeAction) {
    /// Add action.
    ZIMFriendListChangeActionAdded = 0,
    /// Delete action.
    ZIMFriendListChangeActionDeleted = 1
};

/// friend  application list update action.
typedef NS_ENUM(NSInteger, ZIMFriendApplicationListChangeAction) {
    /// Add action.
    ZIMFriendApplicationListChangeActionAdded = 0,
    /// Delete action.
    ZIMFriendApplicationListChangeActionDeleted = 1
};

/// Friend application type.
typedef NS_ENUM(NSInteger, ZIMFriendApplicationType) {
    /// Unknown friend application type.
    ZIMFriendApplicationTypeUnknown = -1,
    /// Friend application type none.
    ZIMFriendApplicationTypeNone = 0,
    /// Applications received.
    ZIMFriendApplicationTypeReceived = 1,
    /// Application sent.
    ZIMFriendApplicationTypeSent = 2,
    /// Both parties sent friend applications to each other.
    ZIMFriendApplicationTypeBoth = 3
};

/// Friend application state.
typedef NS_ENUM(NSInteger, ZIMFriendApplicationState) {
    /// Unknown friend application state.
    ZIMFriendApplicationStateUnknown = -1,
    /// Awaiting response.
    ZIMFriendApplicationStateWaiting = 1,
    /// Accepted.
    ZIMFriendApplicationStateAccepted = 2,
    /// Rejected.
    ZIMFriendApplicationStateRejected = 3,
    /// The friend application has expired.
    ZIMFriendApplicationStateExpired = 4,
    /// The friend application is disabled.
    ZIMFriendApplicationStateDisabled = 5
};

/// Check the friend relationship type.
typedef NS_ENUM(NSInteger, ZIMFriendRelationCheckType) {
    /// Check the friend relationship from both sides.
    ZIMFriendRelationCheckTypeBoth = 0,
    /// Check the friend relationship from one side only.
    ZIMFriendRelationCheckTypeSingle = 1
};

/// Delete friend type.
typedef NS_ENUM(NSInteger, ZIMFriendDeleteType) {
    /// Delete the friend from both sides.
    ZIMFriendDeleteTypeBoth = 0,
    /// Delete the friend from one side only.
    ZIMFriendDeleteTypeSingle = 1
};

/// Friend relationship type.
typedef NS_ENUM(NSInteger, ZIMUserRelationType) {
    /// Unknown relation type.
    ZIMUserRelationTypeUnknown = 0,
    /// No friendship from the user's perspective.
    ZIMUserRelationTypeSingleNo = 1,
    /// Friendship exists from the user's perspective.
    ZIMUserRelationTypeSingleHave = 2,
    /// No friendship from either side.
    ZIMUserRelationTypeBothAllNo = 3,
    /// The user has added the other as a friend, but not vice versa.
    ZIMUserRelationTypeBothSelfHave = 4,
    /// The other party has added the user as a friend, but not vice versa.
    ZIMUserRelationTypeBothOtherHave = 5,
    /// Both parties are friends with each other.
    ZIMUserRelationTypeBothAllHave = 6
};

/// blacklist update action.
typedef NS_ENUM(NSInteger, ZIMBlacklistChangeAction) {
    /// Add action.
    ZIMBlacklistChangeActionAdded = 0,
    /// Removed action.
    ZIMBlacklistChangeActionRemoved = 1
};

/// Type of contact information for the VoIP initiator.
typedef NS_ENUM(NSInteger, ZIMCXHandleType) {
    /// Generic handle type.
    ZIMCXHandleTypeGeneric = 1,
    /// Phone number handle type.
    ZIMCXHandleTypePhoneNumber = 2,
    /// Email address handle type.
    ZIMCXHandleTypeEmailAddress = 3
};

/// Geofencing type.
typedef NS_ENUM(NSInteger, ZIMGeofencingType) {
    /// The default type.
    ZIMGeofencingTypeNone = 0,
    /// Federated mode.
    ZIMGeofencingTypeInclude = 1,
    /// Exclusion mode.
    ZIMGeofencingTypeExclude = 2
};

/// Geofencing Area
typedef int ZIMGeofencingArea;
#define ZIMGeofencingAreaCN 2
#define ZIMGeofencingAreaNA 3
#define ZIMGeofencingAreaEU 4
#define ZIMGeofencingAreaAS 5
#define ZIMGeofencingAreaIN 6

/// Platform on which the SDK runs.
typedef NS_ENUM(NSInteger, ZIMPlatformType) {
    /// Windows.
    ZIMPlatformTypeWin = 1,
    /// iOS.
    ZIMPlatformTypeIPhoneOS = 2,
    /// Android.
    ZIMPlatformTypeAndroid = 3,
    /// MacOS.
    ZIMPlatformTypeMacOS = 4,
    /// Linux.
    ZIMPlatformTypeLinux = 5,
    /// Web.
    ZIMPlatformTypeWeb = 6,
    /// Mini program.
    ZIMPlatformTypeMiniProgram = 7,
    /// iPad.
    ZIMPlatformTypeIPadOS = 9,
    /// HarmonyOS (OHOS) platform.
    ZIMPlatformTypeOHOS = 10,
    /// Platforms not mentioned above.
    ZIMPlatformTypeUnknown = 32
};

/// User online status.
typedef NS_ENUM(NSInteger, ZIMUserOnlineStatus) {
    /// Online. The user is in this state when the user is logged in and the network status is good.
    ZIMUserOnlineStatusOnline = 0,
    /// Offline. The user does not call logout to actively logout because the network is disconnected, the app is killed, the background is withdrawn, and the screen is locked. The user will be in this state after the long background link is disconnected.
    ZIMUserOnlineStatusOffline = 1,
    /// Log out. User active logout will be in this state.
    ZIMUserOnlineStatusLogout = 2,
    /// Unknown status. Guaranteed enumeration.
    ZIMUserOnlineStatusUnknown = 99
};

/// The action type for list changes.
typedef NS_ENUM(NSInteger, ZIMListChangeAction) {
    /// An item was added.
    ZIMListChangeActionAdded = 0,
    /// An item was deleted.
    ZIMListChangeActionDeleted = 1
};

/// The action type for community list changes.
typedef NS_ENUM(NSInteger, ZIMCommunityListChangeAction) {
    /// A community was added.
    ZIMCommunityListChangeActionAdded = 0,
    /// A community was deleted.
    ZIMCommunityListChangeActionDeleted = 1,
    /// A community was updated.
    ZIMCommunityListChangeActionUpdated = 2
};

/// The enter type for community members.
typedef NS_ENUM(NSInteger, ZIMCommunityMemberEnterType) {
    /// Unknown enter type.
    ZIMCommunityMemberEnterTypeUnknown = 0,
    /// The member joined when the community was created.
    ZIMCommunityMemberEnterTypeCommunityCreated = 1,
    /// The member actively joined the community.
    ZIMCommunityMemberEnterTypeCommunityJoined = 2,
    /// The member was invited to join the community.
    ZIMCommunityMemberEnterTypeCommunityInvited = 3
};

/// The state change type for community members.
typedef NS_ENUM(NSInteger, ZIMCommunityMemberChangeState) {
    /// The member exited the community.
    ZIMCommunityMemberChangeStateExited = 0,
    /// The member entered the community.
    ZIMCommunityMemberChangeStateEntered = 1
};

/// The action type for community member status changes.
typedef NS_ENUM(NSInteger, ZIMCommunityMemberChangeAction) {
    /// Unknown action.
    ZIMCommunityMemberChangeActionUnknown = 0,
    /// The member actively joined the community.
    ZIMCommunityMemberChangeActionJoined = 1,
    /// The member was invited to join the community.
    ZIMCommunityMemberChangeActionInvited = 2,
    /// The member actively left the community.
    ZIMCommunityMemberChangeActionLeft = 3,
    /// The member was kicked out of the community.
    ZIMCommunityMemberChangeActionKickedOut = 4
};

/// The type of community channel.
typedef NS_ENUM(NSInteger, ZIMCommunityChannelType) {
    /// Unknown channel.
    ZIMCommunityChannelTypeUnknown = -1,
    /// Default channel, automatically created when the community is created.
    ZIMCommunityChannelTypeGeneral = 0,
    /// Public channel, visible to all members of the community.
    ZIMCommunityChannelTypePublic = 1,
    /// Private channel, visible only to specific members.
    ZIMCommunityChannelTypePrivate = 2
};

/// The action type for community channel list changes.
typedef NS_ENUM(NSInteger, ZIMCommunityChannelListChangeAction) {
    /// A community channel was added.
    ZIMCommunityChannelListChangeActionAdded = 0,
    /// A community channel was deleted.
    ZIMCommunityChannelListChangeActionDeleted = 1,
    /// A community channel was updated.
    ZIMCommunityChannelListChangeActionUpdated = 2
};

/// The mute mode for community channels.
typedef NS_ENUM(NSInteger, ZIMCommunityChannelMuteMode) {
    /// No mute mode.
    ZIMCommunityChannelMuteModeNone = 0,
    /// Normal mute mode; only administrators and the owner can speak.
    ZIMCommunityChannelMuteModeNormal = 1,
    /// All members are muted.
    ZIMCommunityChannelMuteModeAll = 2,
    /// Custom mute mode.
    ZIMCommunityChannelMuteModeCustom = 3
};

/// The mute type for community members.
typedef NS_ENUM(NSInteger, ZIMCommunityMemberMuteType) {
    /// Not muted.
    ZIMCommunityMemberMuteTypeNone = 0,
    /// Muted at the community level.
    ZIMCommunityMemberMuteTypeCommunity = 1,
    /// Muted at the community channel level.
    ZIMCommunityMemberMuteTypeChannel = 2
};

/// Verification mode for joining the community.
typedef NS_ENUM(NSInteger, ZIMCommunityJoinMode) {
    /// Anyone can join the community directly.
    ZIMCommunityJoinModeAny = 0,
    /// Join requires approval from owner or admin.
    ZIMCommunityJoinModeAuth = 1,
    /// Join and application are forbidden.
    ZIMCommunityJoinModeForbid = 2
};

/// Community application type.
typedef NS_ENUM(NSInteger, ZIMCommunityApplicationType) {
    /// Unknown community application type.
    ZIMCommunityApplicationTypeUnknown = -1,
    /// None.
    ZIMCommunityApplicationTypeNone = 0,
    /// Join type.
    ZIMCommunityApplicationTypeJoin = 1,
    /// Invite type.
    ZIMCommunityApplicationTypeInvite = 2,
    /// Be invite type.
    ZIMCommunityApplicationTypeBeInvite = 3
};

/// Community application state.
typedef NS_ENUM(NSInteger, ZIMCommunityApplicationState) {
    /// Unknown community application state.
    ZIMCommunityApplicationStateUnknown = -1,
    /// Awaiting response.
    ZIMCommunityApplicationStateWaiting = 1,
    /// Accepted.
    ZIMCommunityApplicationStateAccepted = 2,
    /// Rejected.
    ZIMCommunityApplicationStateRejected = 3,
    /// Expired.
    ZIMCommunityApplicationStateExpired = 4,
    /// Disabled.
    ZIMCommunityApplicationStateDisabled = 5,
    /// Cancelled by the applicant.
    ZIMCommunityApplicationStateCancelled = 6,
    /// The applicant has already joined the community in other ways (such as being invited), and the application is invalid.
    ZIMCommunityApplicationStateJoined = 7
};

/// Community application list change action.
typedef NS_ENUM(NSInteger, ZIMCommunityApplicationListAction) {
    /// Add action.
    ZIMCommunityApplicationListActionAdded = 0,
    /// Delete action.
    ZIMCommunityApplicationListActionDeleted = 1,
    /// Update action.
    ZIMCommunityApplicationListActionUpdated = 2
};

/// The notification status for community messages.
typedef NS_ENUM(NSInteger, ZIMCommunityMessageNotificationStatus) {
    /// Message notifications are enabled.
    ZIMCommunityMessageNotificationStatusNotify = 1,
    /// Do not disturb mode is enabled.
    ZIMCommunityMessageNotificationStatusDoNotDisturb = 2
};

/// Community member role
typedef int ZIMCommunityMemberRole;
#define ZIMCommunityMemberRoleOwner 1
#define ZIMCommunityMemberRoleAdmin 2
#define ZIMCommunityMemberRoleMember 3

/// The repeat mode of the do-not-disturb rule.
typedef NS_ENUM(NSInteger, ZIMUserOfflinePushDoNotDisturbRepeatMode) {
    /// Placeholder for an unset value, or a repeat mode reported by the server that this SDK does not recognize.
    ZIMUserOfflinePushDoNotDisturbRepeatModeUnknown = -1,
    /// No repeat: the rule takes effect only on the day it is saved.
    ZIMUserOfflinePushDoNotDisturbRepeatModeNone = 1,
    /// Repeat every day.
    ZIMUserOfflinePushDoNotDisturbRepeatModeDaily = 2,
    /// Repeat on custom days, used with the customRepeatDays bitmask.
    ZIMUserOfflinePushDoNotDisturbRepeatModeCustom = 3
};

/// Error infomation
///
/// Description: Error infomation.
@interface ZIMError : NSObject

/// Description: The storage path of the log files. Refer to the official website document for the default path.
@property (nonatomic, assign) ZIMErrorCode code;

/// Description: Error infomation description.
@property (nonatomic, copy) NSString *message;

@end

/// ZIM application configuration, including AppID and AppSign.
@interface ZIMAppConfig : NSObject

/// Description:AppID, please go to the ZEGO official website console to apply for it. Required: Required.
@property (nonatomic, assign) unsigned int appID;

/// Description:AppSign, please go to the ZEGO official website console to apply for it. Required: Required.
@property (nonatomic, copy) NSString *appSign;

@end

/// Log configuration
///
/// Description: Configure the storage path of log files and the maximum log file size.
@interface ZIMLogConfig : NSObject

/// The storage path of the log files. Refer to the official website document for the default path.
@property (nonatomic, copy) NSString *logPath;

/// The maximum log file size (Bytes). The default maximum size is 5MB (5 * 1024 * 1024 Bytes)
@property (nonatomic, assign) unsigned long long logSize;

@end

/// Cache configuration
///
/// Description: Configure the storage path of cache files (such as chat records).
@interface ZIMCacheConfig : NSObject

/// The storage path of the cache files. Refer to the official website document for the default path.
@property (nonatomic, copy) NSString *cachePath;

@end

/// User information object.
///
/// Description: Identifies a unique user.
/// Caution: Note that the userID must be unique under the same appID, otherwise mutual kicks out will occur. It is strongly recommended that userID corresponds to the user ID of the business APP, that is, a userID and a real user are fixed and unique, and should not be passed to the SDK in a random userID. Because the unique and fixed userID allows ZEGO technicians to quickly locate online problems.
@interface ZIMUserInfo : NSObject

/// User ID, a string with a maximum length of 32 bytes or less. It is customized by the developer. Only support numbers, English characters and  '!', '#', '$', '%', '&', '(', ')', '+', '-', ':', ';', '<', '=', '.', '>', '?', '@', '[', ']', '^', '_', '{', '}', '|', '~'.
@property (nonatomic, copy) NSString *userID;

/// Description: User name, defined by you. For version 2.0.0 and onwards, the string has a maximum length of 256 bytes.Required: Not required.Privacy reminder: Please do not provide sensitive personal information, including but not limited to mobile phone numbers, ID card numbers, passport numbers, and real names.
@property (nonatomic, copy) NSString *userName;

/// User avatar URL
@property (nonatomic, copy) NSString *userAvatarUrl;

/// User extended data. This field is currently only available in room related interfaces.
@property (nonatomic, copy) NSString *userExtendedData;

/// User Type. This field is used to identify which subclass the current entity belongs to.
@property (nonatomic, assign) ZIMUserInfoType type;

@end

/// User full information object.
///
/// Description: Identifies a unique user.
/// Caution: Note that the userID must be unique under the same appID, otherwise mutual kicks out will occur. It is strongly recommended that userID corresponds to the user ID of the business APP, that is, a userID and a real user are fixed and unique, and should not be passed to the SDK in a random userID. Because the unique and fixed userID allows ZEGO technicians to quickly locate online problems.
@interface ZIMUserFullInfo : NSObject

/// Description: User basic information.
@property (nonatomic, strong) ZIMUserInfo *baseInfo;

@end

/// Data class of the do-not-disturb time rule.
///
/// Available since: 3.3.0 and above.
/// Description: The do-not-disturb time rule. When the rule takes effect, neither message nor call offline push will be delivered.
/// Caution: If the end time is earlier than the start time, the window crosses midnight, for example, 22:00 to 08:00 the next day.
@interface ZIMUserOfflinePushDoNotDisturbRule : NSObject

/// Whether the do-not-disturb rule is enabled.
@property (nonatomic, assign) BOOL enabled;

/// The start hour of the do-not-disturb window. Range: [0, 23].
@property (nonatomic, assign) int startHour;

/// The start minute of the do-not-disturb window. Range: [0, 59].
@property (nonatomic, assign) int startMinute;

/// The end hour of the do-not-disturb window. Range: [0, 23]. If the end time is earlier than the start time, the window crosses midnight.
@property (nonatomic, assign) int endHour;

/// The end minute of the do-not-disturb window. Range: [0, 59].
@property (nonatomic, assign) int endMinute;

/// The repeat mode of the do-not-disturb window. The default value is Unknown (not set): the SDK reports 0 to the server, and the rule takes effect only on the day it is saved (no repeat).
@property (nonatomic, assign) ZIMUserOfflinePushDoNotDisturbRepeatMode repeatMode;

/// Custom repeat days as a bitmask, bit0 = Monday ... bit6 = Sunday. Only takes effect when repeatMode is the custom mode.
@property (nonatomic, assign) int customRepeatDays;

/// When repeatMode is None (the rule takes effect only on the day it is saved), the UNIX timestamp (in seconds) of the end of the once-only do-not-disturb window, recorded by the server when the rule is saved; it is filled when querying the rule or receiving the rule updated callback, and 0 means not recorded. Read-only: the value passed when updating the rule is ignored, the server recomputes it.
@property (nonatomic, assign) unsigned long long onceEndTimestamp;

/// The IANA timezone id of the do-not-disturb window, for example, "Asia/Shanghai" or "America/New_York". The value is passed through as set by the caller without validation: an empty string means not specified and the server computes the window in UTC; a non-empty value is explicitly specified, validated by the server (an invalid id returns an error code), and the window is computed in that timezone (DST aware). When querying the rule or receiving the rule updated callback, this field returns the id stored on the server, which can be used to convert and display the window across multiple devices in different timezones. To follow the device timezone, the caller should obtain the local IANA id and pass it explicitly.
@property (nonatomic, copy) NSString *timeZoneID;

@end

/// Data class of the user's offline push rule.
///
/// Description: Data class of the user's offline push rule.
@interface ZIMUserOfflinePushRule : NSObject

/// With the data in the class member variables notToReceiveOfflinePushPlatforms collocation is used. OnlinePlatforms specified platform, online notToReceiveOfflinePushPlatforms specified platform will not receive offline push.
@property (nonatomic, strong) NSArray<NSNumber *> *onlinePlatforms;

/// With the data in the class member variables onlinePlatforms collocation is used. OnlinePlatforms specified platform, online notToReceiveOfflinePushPlatforms specified platform will not receive offline push.
@property (nonatomic, strong) NSArray<NSNumber *> *notToReceiveOfflinePushPlatforms;

/// The master switch of offline push, default on. When it is false, no offline push (including message push and call push) will be delivered.
@property (nonatomic, assign) BOOL offlinePushEnabled;

/// Whether to receive offline push for messages, default on. It only affects message offline push and does not affect call offline push.
@property (nonatomic, assign) BOOL messageOfflinePushEnabled;

/// Whether to receive offline push for calls, default on. It only affects call offline push and does not affect message offline push.
@property (nonatomic, assign) BOOL callOfflinePushEnabled;

/// The do-not-disturb time rule, which takes effect for both message and call offline push.
@property (nonatomic, strong) ZIMUserOfflinePushDoNotDisturbRule *doNotDisturbRule;

@end

/// User rule configuration.
@interface ZIMUserRule : NSObject

/// The user's current rule information.
@property (nonatomic, strong) ZIMUserOfflinePushRule *offlinePushRule;

@end

/// User status data
///
/// Description: Contains data about the user's online status.
@interface ZIMUserStatus : NSObject

/// A unique identifier for a single user.
@property (nonatomic, copy) NSString *userID;

/// Enumeration that represents the current online status of the user.
@property (nonatomic, assign) ZIMUserOnlineStatus onlineStatus;

/// The list of online platforms of the current user can be used to display the online platforms of the user, such as iPhone online and PC online. Please refer to ZIMPlatform for the meanings of the numbers.
@property (nonatomic, strong) NSArray<NSNumber *> *onlinePlatforms;

/// User-defined status. The default maximum value is 64 bytes. The default expiration time is 1 day. At login, if the field is an empty string (which is the default), the current user's custom state is not modified.
@property (nonatomic, copy) NSString *customStatus;

/// Expired timestamp of the custom status.
@property (nonatomic, assign) long long customStatusExpiredTime;

/// Timestamp when user onlineStatus or customStatus was last changed, whichever is the greater.
@property (nonatomic, assign) long long lastUpdateTime;

/// The timestamp of the last change of the user onlineStatus, which can be used to show that the user was offline/logged in before xxx minutes.
@property (nonatomic, assign) long long lastOnlineStatusUpdateTime;

/// The timestamp when User customStatus was last changed, which can be used to show when the custom status was last changed.
@property (nonatomic, assign) long long lastCustomStatusUpdateTime;

@end

/// User status subscription information. Contains the user's online status, a list of online platforms, subscription expiration time stamps, and more.
///
/// Available since: 2.18.0
/// Description: User status subscription information. Contains the user's online status, a list of online platforms, subscription expiration time stamps, and more.
@interface ZIMUserStatusSubscription : NSObject

/// The online status of the user.
@property (nonatomic, strong) ZIMUserStatus *userStatus;

/// The timestamp when the user's subscription expired.
@property (nonatomic, assign) long long subscribeExpiredTime;

@end

/// Carry user information and rules of the current user.
///
/// Description: Carry user information and rules of the current user.
@interface ZIMSelfUserInfo : NSObject

/// Personal information of the current user.
@property (nonatomic, strong) ZIMUserFullInfo *userFullInfo;

/// Rules for the current user, setting information.
@property (nonatomic, strong) ZIMUserRule *userRule;

/// The online status of the user.
@property (nonatomic, strong) ZIMUserStatus *userStatus;

@end

/// subscribeUsersStatus Configuration items of the online status interface for subscribing users in batches.
///
/// Description: subscribeUsersStatus Configuration items of the online status interface for subscribing users in batches.
@interface ZIMUserStatusSubscribeConfig : NSObject

/// Subscription duration, in minutes.
@property (nonatomic, assign) unsigned int subscriptionDuration;

@end

/// QuerySubscribedUserStatusList query subscription list interface configuration items.
///
/// Description: QuerySubscribedUserStatusList query subscription list interface configuration items.
@interface ZIMSubscribedUserStatusQueryConfig : NSObject

/// List of user IDs to query.
@property (nonatomic, strong) NSArray<NSString *> *userIDs;

@end

/// User custom status update configuration.
///
/// Available since: 2.29.0 and above.
/// Description: Update user custom status parameters.
@interface ZIMUserCustomStatusUpdateConfig : NSObject

/// Duration of user custom status.
@property (nonatomic, assign) long long duration;

@end

/// Error user information class.
///
/// Description: Used to show the failed user and the reason for the failure.
@interface ZIMErrorUserInfo : NSObject

/// User ID, a string with a maximum length of 32 bytes or less. It is customized by the developer. Only support numbers, English characters and '!', '#', '$', '%', '&', '(', ')', '+', '-', ':', ';', '<', '=', '.', '>', '?', '@', '[', ']', '^', '_', '{', '}', '|', '~'.
@property (nonatomic, copy) NSString *userID;

/// Description Reason for the query failure.
@property (nonatomic, assign) unsigned int reason;

@end

/// Configuration of login-related parameters.
///
/// Available since: 2.13.0 and above.
/// Description: Login-related parameters.
/// Use cases: Used to set different parameters during login.
@interface ZIMLoginConfig : NSObject

/// Description: User name.Use cases: Used in the scenario where user nickname is modified during login, leave it blank if no change is needed.Required: No.
@property (nonatomic, copy) NSString *userName;

/// Description: Token carried during login.Use cases: Only pass this parameter in the scenario where token is used for authentication.Required: No.
@property (nonatomic, copy) NSString *token;

/// Description: Whether it is offline login.Use cases: Set this parameter to true when performing offline login.Required: No.Default value: false.
@property (nonatomic, assign) BOOL isOfflineLogin;

/// Description: Custom status.Use cases: Only pass this parameter when you need to customize the user status during login.Required: No.
@property (nonatomic, copy) NSString *customStatus;

/// Description: Expired duration of the custom status.
@property (nonatomic, assign) long long customStatusDuration;

@end

/// User information query configuration.
///
/// Description: User information query configuration, you can choose to query from the local or from the server. Query the unlimited frequency constraints from the local, and query the limited frequency constraints from the server. You can only query the detailed configuration of 10 users within 10 s.
@interface ZIMUsersInfoQueryConfig : NSObject

/// Detail description: Whether to query user details from the server. Query the unlimited frequency constraints from the local, and query the limited frequency constraints from the server. You can only query the detailed configuration of 10 users within 10 s.Required: not required.Default: false.
@property (nonatomic, assign) BOOL isQueryFromServer;

@end

/// The private message template is currently only applicable to the OPPO manufacturer.
///
/// Description: According to [OPUSH DMS template check ability to access instructions](https://open.oppomobile.com/documentation/page/info?id=12391), OPPO in new message classification on the basis of the new push DMS templates, After you have configured the private message template in the OPPO console, if you need to apply the corresponding template during push notifications, you can assign a value to the privateMessageTemplate in ZIMPushConfig.
@interface ZIMOfflinePushPrivateMessageTemplate : NSObject

/// Description: The private message template ID is currently only applicable to OPPO manufacturers. Please fill in the template ID preset in the OPPO Open Platform console.
@property (nonatomic, copy) NSString *templateID;

/// Description: To replace the content of the preset title field in the template, a json string needs to be filled in, such as "{"user_name":" Li Hua "}".
@property (nonatomic, copy) NSString *titleParameters;

/// Description: To replace the content of the preset fields in the template, a json string needs to be filled in, such as "{"city":" Shenzhen "}".
@property (nonatomic, copy) NSString *contentParameters;

@end

/// Provides information about the iOS VoIP offline push.
///
/// Description: Provides information about the iOS VoIP offline push.
@interface ZIMVoIPConfig : NSObject

/// Description: The type of contact information for the VoIP caller, by default, is generic.
@property (nonatomic, assign) ZIMCXHandleType iOSVoIPHandleType;

/// Description: The contact information of the VoIP caller. It is related to iOSVoIPHandleType. When iOSVoIPHandleType is PhoneNumber, the Value is a sequence of digits; when iOSVoIPHandleType is EmailAddress, the Value is an email address; when the contact information is of other types, the Value typically follows some domain-specific format, such as a username, numeric ID, or URL.
@property (nonatomic, copy) NSString *iOSVoIPHandleValue;

/// Description: Video call or not. The default value is audio
@property (nonatomic, assign) BOOL iOSVoIPHasVideo;

@end

/// Description: Offline push configuration.
///
/// Description: Configuration before sending offline push.
@interface ZIMPushConfig : NSObject

/// Description: Used to set the push title.Required: Not required.
@property (nonatomic, copy) NSString *title;

/// Description: Used to set offline push content.Required: Not required.
@property (nonatomic, copy) NSString *content;

/// Description: This parameter is used to set the pass-through field of offline push.Required: Not required.
@property (nonatomic, copy) NSString *payload;

/// Description: Offline push advanced configuration for mapping console Settings, with the maximum of 32 characters and defined by yourself.Required: Not required.
@property (nonatomic, copy) NSString *resourcesID;

/// Description: Used to set the thread ID of offline push.Required: Not required.
@property (nonatomic, copy) NSString *threadID;

/// Description: Push whether to carry corner information switch.
@property (nonatomic, assign) BOOL enableBadge;

/// Description: The incremental index number carried by the push.
@property (nonatomic, assign) int badgeIncrement;

/// Description: If you use Flutter, RN ZPNs, offline push receiving device has iOS and uses VoIP push type, you can customize some VoIP options with this parameter.
@property (nonatomic, strong, nullable) ZIMVoIPConfig *voIPConfig;

/// Description: If you use OPPO Push, you can carry the push template through this field.
@property (nonatomic, strong, nullable)
    ZIMOfflinePushPrivateMessageTemplate *privateMessageTemplate;

@end

/// Add configuration for message reactions.
///
/// Description: Configuration class for adding message reactions.
@interface ZIMMessageReactionAddConfig : NSObject

/// Description: When this value is greater than 0, the same user is allowed to react multiple times with the same reaction type, and the counts from those reactions will be accumulated.
@property (nonatomic, assign) int increaseCount;

@end

/// reaction user information.
///
/// Description: A class describing reaction user.
@interface ZIMMessageReactionUserInfo : NSObject

/// Description: user ID
@property (nonatomic, copy) NSString *userID;

@end

/// message reaction infos
///
/// Description: message reaction infos.
@interface ZIMMessageReaction : NSObject

/// Description: Type of reaction, defined by you, with a maximum length of 32 bytes.
@property (nonatomic, copy) NSString *reactionType;

/// Description: conversationID.
@property (nonatomic, copy) NSString *conversationID;

/// Description: conversation type.
@property (nonatomic, assign) ZIMConversationType conversationType;

/// Detail description: reaction message ID.
@property (nonatomic, assign) long long messageID;

/// Detail description: message sequence.
@property (nonatomic, assign) long long messageSeq;

/// Description: The reaction users number.
@property (nonatomic, assign) unsigned int totalCount;

/// Description:  The reaciton users if included myself.
@property (nonatomic, assign) BOOL isSelfIncluded;

/// Description:  Reaction user info list.
@property (nonatomic, strong) NSArray<ZIMMessageReactionUserInfo *> *userList;

/// Detailed description: The sum count of reaction.
@property (nonatomic, assign) unsigned int sumCount;

@end

/// message reaction infos
///
/// Description: message reaction infos.
@interface ZIMMessageReactionSimpleInfo : NSObject

/// Description: Type of reaction, defined by you, with a maximum length of 32 bytes.
@property (nonatomic, copy) NSString *reactionType;

/// Detailed description: The sum count of reaction.
@property (nonatomic, assign) unsigned int sumCount;

@end

/// message reaction user full information.
///
/// Description: A class describing reaction user.
@interface ZIMMessageReactionUserFullInfo : NSObject

/// Description: user ID
@property (nonatomic, copy) NSString *userID;

/// Description: A list of summary information for the current user’s reactions under this message.
@property (nonatomic, strong) NSArray<ZIMMessageReactionSimpleInfo *> *reactions;

@end

/// User operation change information for message reactions.
///
/// Description: A class that describes reaction change information.
@interface ZIMMessageReactionUserChangeInfo : NSObject

/// user ID.
@property (nonatomic, copy) NSString *userID;

/// Type of reaction, defined by you, with a maximum length of 32 bytes.
@property (nonatomic, copy) NSString *reactionType;

/// reaction change action.
@property (nonatomic, assign) ZIMMessageReactionUserChangeAction action;

/// Description: The sum count for the current reaction type.
@property (nonatomic, assign) unsigned int sumCount;

@end

/// Base class of message lite info object.
///
/// Description: Identifies the basic parameters of a message.
@interface ZIMMessageLiteInfo : NSObject

/// Description: Message type.
@property (nonatomic, assign) ZIMMessageType type;

@end

/// Normal text message lite info object.
@interface ZIMTextMessageLiteInfo : ZIMMessageLiteInfo

/// Description: Text message content.
@property (nonatomic, copy) NSString *message;

@end

/// Custom message lite information.
@interface ZIMCustomMessageLiteInfo : ZIMMessageLiteInfo

/// Description: Custom message content.
@property (nonatomic, copy) NSString *message;

/// Description: Custom message search content.
@property (nonatomic, copy) NSString *searchedContent;

/// Description: Custom message sub-type.
@property (nonatomic, assign) unsigned int subType;

@end

/// Base class for combine message lite info objects.
@interface ZIMCombineMessageLiteInfo : ZIMMessageLiteInfo

/// Description: Combine message title.
@property (nonatomic, copy) NSString *title;

/// Description: Combine message summary.
@property (nonatomic, copy) NSString *summary;

@end

/// Base class for revoke message lite info objects.
@interface ZIMRevokeMessageLiteInfo : ZIMMessageLiteInfo

@end

/// Base class for media message lite info objects.
@interface ZIMMediaMessageLiteInfo : ZIMMessageLiteInfo

/// Description: Media file size.
@property (nonatomic, assign) long long fileSize;

/// Description: Media file name.
@property (nonatomic, copy) NSString *fileName;

/// Description: Media file local path.
@property (nonatomic, copy) NSString *fileLocalPath;

/// Description: Media file download address.
@property (nonatomic, copy) NSString *fileDownloadUrl;

@end

/// Image message lite information.
@interface ZIMImageMessageLiteInfo : ZIMMediaMessageLiteInfo

/// Description: Large image local path.
@property (nonatomic, copy) NSString *largeImageLocalPath;

/// Description: Large image download address.
@property (nonatomic, copy) NSString *largeImageDownloadUrl;

/// Description: Thumbnail image local path.
@property (nonatomic, copy) NSString *thumbnailLocalPath;

/// Description: Thumbnail image download address.
@property (nonatomic, copy) NSString *thumbnailDownloadUrl;

/// Description: Original image size.
@property (nonatomic, assign) CGSize originalImageSize;

/// Description: Large image size.
@property (nonatomic, assign) CGSize largeImageSize;

/// Description: Thumbnail image size.
@property (nonatomic, assign) CGSize thumbnailSize;

@end

/// File message lite information.
@interface ZIMFileMessageLiteInfo : ZIMMediaMessageLiteInfo

@end

/// Audio message lite information.
@interface ZIMAudioMessageLiteInfo : ZIMMediaMessageLiteInfo

/// Description: Audio duration.
@property (nonatomic, assign) unsigned int audioDuration;

@end

/// Video message lite information.
@interface ZIMVideoMessageLiteInfo : ZIMMediaMessageLiteInfo

/// Description: Video duration.
@property (nonatomic, assign) unsigned int videoDuration;

/// Description: Video first frame local path.
@property (nonatomic, copy) NSString *videoFirstFrameLocalPath;

/// Description: Video first frame download address.
@property (nonatomic, copy) NSString *videoFirstFrameDownloadUrl;

/// Description: Video first frame size.
@property (nonatomic, assign) CGSize videoFirstFrameSize;

@end

/// Multiple messages lite information.
@interface ZIMMultipleMessageLiteInfo : ZIMMessageLiteInfo

/// Description: Message list.
@property (nonatomic, strong) NSArray<ZIMMessageLiteInfo *> *messageInfoList;

@end

/// The reply message refers to the information of the source message.
@interface ZIMMessageRepliedInfo : NSObject

/// Description: Message replied state.
@property (nonatomic, assign) ZIMMessageRepliedInfoState state;

/// Description: Replied message lite information.
@property (nonatomic, strong) ZIMMessageLiteInfo *messageInfo;

/// Description: Sender user ID of the replied message.
@property (nonatomic, copy) NSString *senderUserID;

/// Description: Sent time of the replied message.
@property (nonatomic, assign) unsigned long long sentTime;

/// Description: ID of the replied message.
@property (nonatomic, assign) long long messageID;

/// Description: Sequence number of the replied message.
@property (nonatomic, assign) long long messageSeq;

@end

/// Base class of message object
///
/// Description: Identifies the basic parameters of a message.
/// Caution: Some of the parameters, such as Message ID, only have values ​​during the callback. Developers do not need to assign values ​​to these parameters when they actively create this object for sending messages.
@interface ZIMMessage : NSObject

/// Identifies the type of this message.
@property (nonatomic, assign) ZIMMessageType type;

/// Description: The unique ID that identifies this message.Use cases: Can be used to index other messages.Caution: When the developer actively creates a message, there is no need to modify this parameter.This parameter only has a value during callback.
@property (nonatomic, assign) long long messageID;

/// Description: SDK locally generated MessageID, developers do not need to pay attention to.
@property (nonatomic, assign) long long localMessageID;

/// Description: The sequence number of the message.
@property (nonatomic, assign) long long messageSeq;

/// Description：Displays the userID of the sender of this message.
@property (nonatomic, copy) NSString *senderUserID;

/// Description: Conversation ID. Ids of the same conversation type are unique.
@property (nonatomic, copy) NSString *conversationID;

/// Description: The type of conversation to which the message belongs.
@property (nonatomic, assign) ZIMConversationType conversationType;

/// Description: Used to describe whether a message is sent or received.
@property (nonatomic, assign) ZIMMessageDirection direction;

/// Description: Describes the sending status of a message.
@property (nonatomic, assign) ZIMMessageSentStatus sentStatus;

/// Description: Identifies the sending time of a messageUse cases: Used to present the sending time of a message, and can be used for message sorting.Caution: This is a standard UNIX timestamp, in milliseconds.
@property (nonatomic, assign) unsigned long long timestamp;

/// Description:The larger the orderKey, the newer the message, and can be used for ordering messages.
@property (nonatomic, assign) long long orderKey;

/// Detail description: Describes whether the message is a message inserted by the developer through [insertMessageToLocalDB:conversationID:conversationType:senderUserID:callback:].Default: false.
@property (nonatomic, assign) BOOL isUserInserted;

/// Detailed Description: Describe the receipt status of the messageBusiness scenario: used to determine the status of the current message in the receipt message
@property (nonatomic, assign) ZIMMessageReceiptStatus receiptStatus;

/// Description: message extension field Use cases: You can add extended fields to the message and send it to the peer Required: no Caution:the length is 1k, you can contact technical support for configuration Available since: 2.6.0 or higher
@property (nonatomic, copy) NSString *extendedData;

/// Description:  The expandable message field visible only on this end can store additional information locally, Through [updateMessageLocalExtendedData:message:callback:] change and currently has a length limit of 128K. If you have special requirements, please contact ZEGO technical support for configuration.
@property (nonatomic, copy) NSString *localExtendedData;

/// Description: Message statement list, which can carry data strongly related to users such as emoji expressions and voting information.
@property (nonatomic, strong) NSArray<ZIMMessageReaction *> *reactions;

/// Description: Whether the message is pushed by all employees. Required: Internal assignment.
@property (nonatomic, assign) BOOL isBroadcastMessage;

/// Description: Whether to mention everyone. It can be presented as "@User". Use cases: For example, it can be used in sending messages. Required: No. Caution: This value does not add the "@User" to the message text. Developers need to implement it themselves. Available since: 2.14.0 or above
@property (nonatomic, strong) NSArray<NSString *> *mentionedUserIDs;

/// Description: Whether to mention everyone. It can be presented as "@Everyone". Use cases: For example, it can be used in groups or rooms. Required: No. Default value: false. Recommended value: Set to true if you need to mention everyone. Caution: This value does not add the "@Everyone" to the message text. Developers need to implement it themselves. Available since: 2.14.0 or above
@property (nonatomic, assign) BOOL isMentionAll;

/// Description: Message reply information.
@property (nonatomic, strong, nullable) ZIMMessageRepliedInfo *repliedInfo;

/// Description: Root replied count.
@property (nonatomic, assign) unsigned int rootRepliedCount;

/// Whether the message was sent by the server.
@property (nonatomic, assign) BOOL isServerMessage;

/// The internal callback ID of the message.
@property (nonatomic, copy) NSString *cbInnerID;

/// Description: The userID of the message editor.
@property (nonatomic, copy) NSString *editorUserID;

/// Description: The time of message editing.
@property (nonatomic, assign) long long editedTime;

/// Indicates whether the message is a group-targeted message.
@property (nonatomic, assign) BOOL isGroupTargetedMessage;

/// Description: The userID of the message pinner.
@property (nonatomic, copy) NSString *pinnedUserID;

/// Description: The time of message pinning.
@property (nonatomic, assign) long long pinnedTime;

/// Description: The timestamp at which the message will be destroyed.
@property (nonatomic, assign) long long destructTime;

@end

/// Base class for media message objects.
///
/// Description: Identifies a media message.
/// Caution: This base class is the basis of all media messages and contains the properties required by media messages.
@interface ZIMMediaMessage : ZIMMessage

/// Detail description: The local path of the media message. Required: If a local file is sent, this parameter must be set by the sender. Otherwise, the message fails to be sent.
@property (nonatomic, copy) NSString *fileLocalPath;

/// Detail description: The external download url of the media message is used for the developer to transparently transmit the media file to other users by filling in this URL when the developer uploads the media file to his own server.Required or not: If an external URL is sent, this parameter is mandatory on the sender end.
@property (nonatomic, copy) NSString *fileDownloadUrl;

/// Detail description: The unique ID of the media file. Required or not: The sender does not need to fill in, this value is generated by the SDK.
@property (nonatomic, copy) NSString *fileUID;

/// Detail description: The filename of the media file. Required or not: If you are sending an external URL, you need to fill in this value and include the file extension. If a local file is sent, the value is optional.
@property (nonatomic, copy) NSString *fileName;

/// Detail description: The size of the media file. Required or not: The sender does not need to fill in, this value is generated by the SDK.
@property (nonatomic, assign) long long fileSize;

@end

/// Normal text message object.
///
/// Description: Identifies the basic parameters of a message.
/// Caution: If the Type parameter of the base class is Text during callback, you can force the base class message object to be of this type.
@interface ZIMTextMessage : ZIMMessage

/// The content of the text message.
@property (nonatomic, copy) NSString *message;

/// Description: Initializes the text message object with message content.
- (instancetype)initWithMessage:(NSString *)message;

@end

/// Custom message object.
///
/// Available since: 2.8.0 and above.
/// Description: Identifies a custom message.
/// Caution: When calling back, if the Type parameter of the base class is Custom, the base class message object can be forcibly converted to this class.
@interface ZIMCustomMessage : ZIMMessage

/// The content of the text message.
@property (nonatomic, copy) NSString *message;

/// Description: The search content of the message.
@property (nonatomic, copy) NSString *searchedContent;

/// Description: The subtype of the message, which is used by customers to customize the usage of different custom messages. Required: The sender is required, otherwise the message will fail to be sent.
@property (nonatomic, assign) unsigned int subType;

/// Description: Initializes the custom message object with message content and subtype.
- (instancetype)initWithMessage:(NSString *)message subType:(unsigned int)subType;

@end

/// Custom binary message object.
///
/// Description: Identifies a binary message.
/// Caution: If the Type parameter of the base class is Custom during callback, you can force the base class message object to be of this type.
@interface ZIMCommandMessage : ZIMMessage

/// The content of the custom message.
@property (nonatomic, copy) NSData *message;

/// Description: Initializes the command message object with binary message content.
- (instancetype)initWithMessage:(NSData *)message;

@end

/// Barrage message class.
///
/// Description: The barrage message class does not appear in the session and does not store historical messages.
@interface ZIMBarrageMessage : ZIMMessage

/// Description: The content of the barrage message.
@property (nonatomic, copy) NSString *message;

/// Description: Initializes the barrage message object with barrage message content.
- (instancetype)initWithMessage:(NSString *)message;

@end

/// Image message object.
///
/// Description: Identifies the basic parameters of a message.
/// Caution: If the Type parameter of the base class is Image during callback, you can force the base class message object to be of this type.
@interface ZIMImageMessage : ZIMMediaMessage

/// Detail description: Thumbnail external download URL of the image file. When developers upload thumbnails to their own servers, the SDK can pass through this field to other users. Required or not: optional on the sender side, this field will only take effect when fileDownloadUrl is filled in.
@property (nonatomic, copy) NSString *thumbnailDownloadUrl;

/// Detailed description: The thumbnail local path of the image file. Required or not: The sender does not need to fill in it. After calling [downloadMediaFileWithMessage:fileType:config:progress:callback:] to download, the SDK will generate this value.
@property (nonatomic, copy) NSString *thumbnailLocalPath;

/// Detail description: large Image external download URL of the image file. When developers upload large Images to their own servers, the SDK can pass through this field to other users.Required or not: optional on the sender side, this field will only take effect when fileDownloadUrl is filled in.
@property (nonatomic, copy) NSString *largeImageDownloadUrl;

/// Detailed description: The large image local path of the image file. Required or not: The sender does not need to fill in it. After calling [downloadMediaFileWithMessage:fileType:config:progress:callback:] to download, the SDK will generate this value.
@property (nonatomic, copy) NSString *largeImageLocalPath;

/// Detailed description: The size of the original image.
@property (nonatomic, assign) CGSize originalImageSize;

/// Detailed description: The size of the large image.
@property (nonatomic, assign) CGSize largeImageSize;

/// Detailed description: The size of the thumbnail image.
@property (nonatomic, assign) CGSize thumbnailSize;

/// Description: Initializes the image message object with the local image file path.
- (instancetype)initWithFileLocalPath:(NSString *)fileLocalPath;

@end

/// File message object.
///
/// Description: Identifies the basic parameters of a message.
/// Caution: If the Type parameter of the base class is File during callback, you can force the base class message object to be of this type.
@interface ZIMFileMessage : ZIMMediaMessage

/// Description: Initializes the file message object with the local file path.
- (instancetype)initWithFileLocalPath:(NSString *)fileLocalPath;

@end

/// Audio message object.
///
/// Description: Identifies the basic parameters of a message.
/// Caution: If the Type parameter of the base class is Audio during callback, you can force the base class message object to be of this type.
@interface ZIMAudioMessage : ZIMMediaMessage

/// Detail description: The duration of the audio file. Required: Required by the sender, if not filled, the audio message will fail to be sent When sending local audio messages.
@property (nonatomic, assign) unsigned int audioDuration;

/// Description: Initializes the audio message object with the local audio file path and duration.
- (instancetype)initWithFileLocalPath:(NSString *)fileLocalPath
                        audioDuration:(unsigned int)audioDuration;

@end

/// Video message object.
///
/// Description: Identifies a video message.
/// Caution: When the Type parameter of the base class in the callback is Video, the base class message object can be cast to this class.
/// Restrictions: Only video files with H264 and H265 encoding formats are supported for getting the width and height of the first frame after the video message is sent successfully.
@interface ZIMVideoMessage : ZIMMediaMessage

/// Detail description: The duration of the video file. Required: Required by the sender, if not filled, the video message will fail to be sent when sending local video messages.
@property (nonatomic, assign) unsigned int videoDuration;

/// Detail description: Video first frame external download URL of the video file. When developers upload thumbnails to their own servers, the SDK can pass through this field to other users. Required or not: optional on the sender side, this field will only take effect when fileDownloadUrl is filled in.
@property (nonatomic, copy) NSString *videoFirstFrameDownloadUrl;

/// Detailed description: The video first frame local path of the video file. Required or not: The sender does not need to fill in it. After calling [downloadMediaFileWithMessage:fileType:config:progress:callback:] to download, the SDK will generate this value.
@property (nonatomic, copy) NSString *videoFirstFrameLocalPath;

/// Detailed description: The size of the first frame of the video.
@property (nonatomic, assign) CGSize videoFirstFrameSize;

/// Description: Initializes the video message object with the local video file path and duration.
- (instancetype)initWithFileLocalPath:(NSString *)fileLocalPath
                        videoDuration:(unsigned int)videoDuration;

@end

/// Base class for revoke message objects.
///
/// Description: Identifies a revoke message.
/// Caution: This base class is the basis of all revoke messages and contains the properties required by revoke messages.
@interface ZIMRevokeMessage : ZIMMessage

/// Detail description: revoke type.
@property (nonatomic, assign) ZIMRevokeType revokeType;

/// Detail description: revoke timestamp.
@property (nonatomic, assign) unsigned long long revokeTimestamp;

/// Detail description: operated user ID.
@property (nonatomic, copy) NSString *operatedUserID;

/// Description: original message type
@property (nonatomic, assign) ZIMMessageType originalMessageType;

/// Detail description: original text message content, if the message to be revoked is not a text message, this field is empty.
@property (nonatomic, copy) NSString *originalTextMessageContent;

/// Detail description: revoke extended data.
@property (nonatomic, copy) NSString *revokeExtendedData;

/// Detail description: revoke status.
@property (nonatomic, assign) ZIMMessageRevokeStatus revokeStatus;

@end

/// Base class for combine message objects.
///
/// Description: Identifies a combine message.
/// Caution: This base class is the basis of all combine messages and contains the properties required by combine messages.
/// Available since: 2.14.0 and above.
@interface ZIMCombineMessage : ZIMMessage

/// Detail description: Combine message title.
@property (nonatomic, copy) NSString *title;

/// Detail description: The summary of combine message.
@property (nonatomic, copy) NSString *summary;

/// Detail description: Combine ID, internal used
@property (nonatomic, copy) NSString *combineID;

/// List of child messages
@property (nonatomic, strong) NSArray<ZIMMessage *> *messageList;

/// Description: Initializes the combine message object with title, summary, and message list.
- (instancetype)initWithTitle:(NSString *)title
                      summary:(unsigned int)summary
                  messageList:(NSArray<ZIMMessage *> *)messageList;

@end

@class ZIMTipsMessageChangeInfo;
/// Tips message object.
///
/// Description: Identifies a tips info message.
/// Caution: If the Type parameter of the base class is Tips during callback, you can force the base class message object to be of this type.
@interface ZIMTipsMessage : ZIMMessage

/// Detail description: Tips event type.
@property (nonatomic, assign) ZIMTipsMessageEvent event;

/// Detail description: Operated user information.
@property (nonatomic, strong) ZIMUserInfo *operatedUser;

/// Detail description: Target user list.
@property (nonatomic, strong) NSArray<ZIMUserInfo *> *targetUserList;

/// Detail description: Change information.
@property (nonatomic, strong, nullable) ZIMTipsMessageChangeInfo *changeInfo;

@end

/// Multiple message object.
@interface ZIMMultipleMessage : ZIMMessage

/// Detail description: List of content in the multiple message.
@property (nonatomic, strong) NSArray<ZIMMessageLiteInfo *> *messageInfoList;

/// Detail description: List of failed index in the multiple message.
@property (nonatomic, strong) NSArray<NSNumber *> *failedIndexList;

/// Description: Initializes the multiple message object with a message info list.
- (instancetype)initWithMessageInfoList:(NSArray<ZIMMessageLiteInfo *> *)messageInfoList;

@end

/// Reply to the root message of the message tree.
@interface ZIMMessageRootRepliedInfo : NSObject

/// Description: Message replied state.
@property (nonatomic, assign) ZIMMessageRepliedInfoState state;

/// Description: Root message.
@property (nonatomic, strong, nullable) ZIMMessage *message;

/// Description: Sender user ID of the root message.
@property (nonatomic, copy) NSString *senderUserID;

/// Description: Sent time of the root message.
@property (nonatomic, assign) long long sentTime;

/// Description: Root replied count.
@property (nonatomic, assign) unsigned int repliedCount;

@end

/// Information about the number of replies in the reply message tree.
@interface ZIMMessageRootRepliedCountInfo : NSObject

/// Description: Message ID.
@property (nonatomic, assign) long long messageID;

/// Description: Conversation ID.
@property (nonatomic, copy) NSString *conversationID;

/// Description: Conversation type.
@property (nonatomic, assign) ZIMConversationType conversationType;

/// Description: Root replied count.
@property (nonatomic, assign) unsigned int count;

@end

/// message mention information.
///
/// message mention information.
@interface ZIMMessageMentionedInfo : NSObject

/// Description: Message ID, used to match the notification information to which message it belongs toRequired or not: Developers do not need to fill in.
@property (nonatomic, assign) long long messageID;

/// Description: Message sequence number, used to match the notification information to which message it belongs toRequired or not: Developers do not need to fill in.
@property (nonatomic, assign) long long messageSeq;

/// Description: From which user. Required:  Developers do not need to fill in.
@property (nonatomic, copy) NSString *fromUserID;

/// Details Description: Type of notification, used to distinguish between reminding oneself and reminding everyone. Required: Developers do not need to fill in.
@property (nonatomic, assign) ZIMMessageMentionedType type;

@end

/// A structure in which the message receiving event carries relevant information.
@interface ZIMMessageReceivedInfo : NSObject

/// Description: The ID of conversation.
@property (nonatomic, copy) NSString *conversationID;

/// Description: The type of conversation.
@property (nonatomic, assign) ZIMConversationType conversationType;

/// Description: Whether it is an offline message.
@property (nonatomic, assign) BOOL isOfflineMessage;

@end

/// Configurations related to sending messages.
///
/// Description: Configurations related to sending messages.
@interface ZIMMessageSendConfig : NSObject

/// Configuration for sending offline push notifications. If the Android or iOS platform is integrated, configuring this property is strongly recommended. Required: No.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

/// The enum value used to set the message priority. Required: Yes.
@property (nonatomic, assign) ZIMMessagePriority priority;

/// Whether the message includes a receipt when it is sent. Use this property when a receipt is required for a message. Required: No. Default value: [NO].
@property (nonatomic, assign) BOOL hasReceipt;

/// Whether to send offline push notifications to the users mentioned in the message's mentionedUserIDs when the message is sent. Required: No.
@property (nonatomic, assign) BOOL isNotifyMentionedUsers;

/// Whether to resend a message that failed to be sent. This property can be set to [YES] only for messages whose sending status is [ZIMMessageSentStatusFailed]. Required: No. Default value: [NO].
@property (nonatomic, assign) BOOL isRetrySend;

/// Whether a message that would normally affect the recipient's unread message count should be excluded from that count when sent. Required: No. Default value: [NO].
@property (nonatomic, assign) BOOL disableUnreadMessageCount;

/// Whether to allow some sub-messages to fail when sending a combined message. Required: No. Default value: [NO].
@property (nonatomic, assign) BOOL isAllowMultipleMessagePartialFailed;

/// The target userID to which this one-to-one chat message is delivered. This property needs to be specified only when userID and conversationID are different. Contact ZEGO technical support to enable this configuration before use. Required: No.
@property (nonatomic, copy) NSString *toPeerUserID;

@end

/// Example Query message configuration.
///
/// Description: Example Query the configurations of messages.
@interface ZIMMessageQueryConfig : NSObject

/// Description: Query the anchor point of the message. Required: This parameter is not required for the first query but is required for subsequent paging queries.
@property (nonatomic, strong, nullable) ZIMMessage *nextMessage;

/// Description: Number of query messages. Required: not required.
@property (nonatomic, assign) unsigned int count;

/// Description: Indicates whether the query is in reverse order. Required: not required. Default value: false.
@property (nonatomic, assign) BOOL reverse;

/// Description: Sets the mode for querying historical messages. Since the SDK can determine whether local data is complete and therefore return historical messages more quickly, it is recommended to use the default value in most cases. Required: No.
@property (nonatomic, assign) ZIMMessageQueryMode mode;

@end

/// Revoke configurations related to messages.
///
/// Description: Revoke configurations related to messages.
@interface ZIMMessageRevokeConfig : NSObject

/// Description: Configures the offline push function, If Android or iOS platform is integrated, it is strongly recommended to configure this. Required: Not required.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

/// Description: revoking additional messages. Required: Not required.
@property (nonatomic, copy) NSString *revokeExtendedData;

@end

/// Delete message configuration.
///
/// Description: Delete configurations related to messages.
@interface ZIMMessageDeleteConfig : NSObject

/// Whether to also delete the message from the server. If this property is set to [YES], the message deletion is synchronized to the current user's other devices. Required: No. Default value: [YES].
@property (nonatomic, assign) BOOL isAlsoDeleteServerMessage;

/// Whether to delete the message for everyone in the conversation. If this property is set to [YES], users in one-to-one conversations and regular group members can delete only messages they sent, while group owners and administrators can also delete messages sent by other members. This property is supported only by [deleteMessages:conversationID:conversationType:config:callback:] and is not currently supported by [deleteAllMessageByConversationID:conversationType:config:callback:] or [deleteAllConversationMessagesWithConfig:callback:]. Required: No. Default value: [NO].
@property (nonatomic, assign) BOOL isAlsoDeleteForEveryone;

@end

/// Deleted message information.
///
/// Description: Information class for deleted messages.
@interface ZIMMessageDeletedInfo : NSObject

/// Description: Conversation ID.
@property (nonatomic, copy) NSString *conversationID;

/// Description: Conversation type.
@property (nonatomic, assign) ZIMConversationType conversationType;

/// [zim:messageDeleted:] Indicates the cause of being triggered.
@property (nonatomic, assign) ZIMMessageDeleteType messageDeleteType;

/// List of deleted messages. Valid when [ZIMMessageDeleteType] is [ZIMMessageDeleteTypeMessageListDeleted].
@property (nonatomic, strong) NSArray<ZIMMessage *> *messageList;

@end

/// The incoming message object is given a localMessgeID and returned.
///
/// @param message Message object.
typedef void (^ZIMMessageAttachedCallback)(ZIMMessage *message);

/// Progress callback for sending media messages.
///
/// @param message Media message object.
/// @param currentFileSize Current file size.
/// @param totalFileSize Total file size.
typedef void (^ZIMMediaUploadingProgress)(ZIMMediaMessage *message,
                                          unsigned long long currentFileSize,
                                          unsigned long long totalFileSize);

/// Callback for multiple media files upload progress.
///
/// @param message Multiple media message object.
/// @param currentFileSize Current file size.
/// @param totalFileSize Total file size.
/// @param messageInfoIndex Current message index.
/// @param currentIndexFileSize Current index file size.
/// @param totalIndexFileSize Total index file size.
typedef void (^ZIMMultipleMediaUploadingProgress)(ZIMMultipleMessage *message,
                                                  unsigned long long currentFileSize,
                                                  unsigned long long totalFileSize,
                                                  unsigned int messageInfoIndex,
                                                  unsigned long long currentIndexFileSize,
                                                  unsigned long long totalIndexFileSize);

/// The notification callback when the message is sent, you can get the relevant information before the message object is sent through this notification
///
/// Description: Through this notification, developers can obtain relevant information before the message object is sent, such as localMessageID, etc.
/// Use cases: When developers need to record and cache relevant information before sending a message, they can obtain it by listening to the notification.
/// Caution: If no monitoring is required, it can be passed [nil].
@interface ZIMMessageSendNotification : NSObject

/// Detail description: After the message falls into the local DB, the notification will be called back before the message is sent to the server. Business scenario: This interface can be used when the developer needs to obtain the relevant information in the message in advance before sending the message. Required: not required. If no monitoring is required, it can be passed empty. Default: empty.
@property (nonatomic, copy, nullable) ZIMMessageAttachedCallback onMessageAttached;

/// Description: Media file upload progress.
@property (nonatomic, copy, nullable) ZIMMediaUploadingProgress onMediaUploadingProgress;

/// Description: Multiple media file upload progress.
@property (nonatomic, copy, nullable)
    ZIMMultipleMediaUploadingProgress onMultipleMediaUploadingProgress;

@end

/// The notification callback when the media message is sent, you can get the relevant information before the message object is sent through this notification
///
/// Description: Through this notification, developers can obtain relevant information before the message object is sent, such as localMessageID, etc.
/// Use cases: When developers need to record and cache relevant information before sending a message, they can obtain it by listening to the notification.
/// Caution: If no monitoring is required, it can be passed [nil].
@interface ZIMMediaMessageSendNotification : NSObject

/// Detail description: After the message falls into the local DB, the notification will be called back before the message is sent to the server. Business scenario: This interface can be used when the developer needs to obtain the relevant information in the message in advance before sending the message. Required: not required. If no monitoring is required, it can be passed [nil]. Default: [nil].
@property (nonatomic, copy, nullable) ZIMMessageAttachedCallback onMessageAttached;

/// Callback for media upload progress.
@property (nonatomic, copy, nullable) ZIMMediaUploadingProgress onMediaUploadingProgress;

@end

/// receipt information.
///
/// Description: receipt information.
@interface ZIMMessageReceiptInfo : NSObject

/// Detail description: receipt status.
@property (nonatomic, assign) ZIMMessageReceiptStatus status;

/// Detailed Description: Message ID. Business scenario: Developers can match the loaded message list according to this ID. Is it required: No, SDK fills in.
@property (nonatomic, assign) long long messageID;

/// Session ID.
@property (nonatomic, copy) NSString *conversationID;

/// Session type.
@property (nonatomic, assign) ZIMConversationType conversationType;

/// Description: Number of read members.
@property (nonatomic, assign) unsigned int readMemberCount;

/// Description: Number of unread members.
@property (nonatomic, assign) unsigned int unreadMemberCount;

/// Description: Number of delivered members.
@property (nonatomic, assign) unsigned int deliveredMemberCount;

/// Description: Whether it is self-operated by multi-terminal.
@property (nonatomic, assign) BOOL isSelfOperated;

/// Description: All the recipients have read the timestamp of that moment.
@property (nonatomic, assign) long long readTime;

@end

/// Configuration for querying reaction user list
///
/// Description: When querying reaction member, you need to configure this object.
@interface ZIMMessageReactionUserQueryConfig : NSObject

/// Description: The flag of the paging query. For the first query, set this field to an empty string. If the "nextFlag" field of the [ZIMMessageReactionUserListQueriedCallback] callback is not an empty string, it needs to be set here to continue the query on the next page.Required: Not required.
@property (nonatomic, assign) unsigned long long nextFlag;

/// Description: How many members are retrieved in one query, 100 at most.Caution: To obtain members in pages to reduce overhead, it is recommended to obtain within 20 members at a time. If the value is 0, the SDK will query 100 members by default.Required: Required.
@property (nonatomic, assign) unsigned int count;

/// Description: reaction type, defined by you.
@property (nonatomic, copy) NSString *reactionType;

@end

/// Notice of Room Message Status Change.
///
/// Description: Notice of Room Message Status Change.
@interface ZIMMessageSentStatusChangeInfo : NSObject

/// message sent status.
@property (nonatomic, assign) ZIMMessageSentStatus status;

/// ZIMMessage.
@property (nonatomic, strong) ZIMMessage *message;

/// This field stores the reason why a message was rejected by ZEGOCLOUD In-app Chat due to interception by the server-side callback on message not sent yer. If you have enabled the ZEGOCLOUD In-app Chat content moderation service and require this field to capture failure reasons caused by failed content moderation, contact ZEGOCLOUD Technical Support for configuration.
@property (nonatomic, copy) NSString *reason;

@end

/// Message search configuration.
///
/// Description: Message search configuration.
@interface ZIMMessageSearchConfig : NSObject

/// Paging fetch flag, which means fetching messages before or after nextMessage, with 'before' or 'after' determined by the order value. On the first search, nextMessage is null. On subsequent searches, nextMessage needs to pass in the last message in the message list queried last time.
@property (nonatomic, strong, nullable) ZIMMessage *nextMessage;

/// count It is recommended to keep the number of items less than 20 to reduce performance overhead.
@property (nonatomic, assign) unsigned int count;

/// When the 'order' is 'DESCENDING' during message search, it means querying messages with sending time earlier than nextMessage. If it's the first message query (i.e. nextMessage is null), then query from the last message stored locally forward. When 'order' is 'ASCENDING', it means querying messages with sending time later than nextMessage. If it's the first message query (i.e. nextMessage is null), then query from the first message stored locally backward. The default is 'DESCENDING'.
@property (nonatomic, assign) ZIMMessageOrder order;

/// Search keywords, up to 5 keywords are supported, otherwise an error will be reported. For example: passing in '1' and '2' will make the search results only show messages that contain both keywords '1' and '2'.
@property (nonatomic, strong) NSArray<NSString *> *keywords;

/// Message types, can be used to specify message types. Support passing in multiple types.
@property (nonatomic, strong) NSArray<NSNumber *> *messageTypes;

/// The subtypes of custom messages have a value range of [0,200]. Developers can use this range to search for specific custom types.
@property (nonatomic, strong) NSArray<NSNumber *> *subMessageTypes;

/// The user ID of the message sender, supporting up to 5 IDs. For example, if 'zego2023' is passed in, the search results will only display all the messages sent by the user 'zego2023' in that conversation.
@property (nonatomic, strong) NSArray<NSString *> *senderUserIDs;

/// The starting point of the search, in milliseconds, with a default value of 0. The format is UTC timestamp.
@property (nonatomic, assign) long long startTime;

/// The ending point of the search, which must be greater than the startTime, in milliseconds. The default value is 0 and the format is UTC timestamp.
@property (nonatomic, assign) long long endTime;

@end

/// Configuration for querying reply message list.
///
/// Description: Configuration class for querying the replied message list.
@interface ZIMMessageRepliedListQueryConfig : NSObject

/// The flag of paginated query. When querying for the first time, set this field to 0. If the 'nextFlag' field of the [queryMessageRepliedListByMessage:config:callback:] callback is not 0, it means that the query has not ended yet. You need to set it here to continue querying the next page.
@property (nonatomic, assign) long long nextFlag;

/// The number of queries per query. The upper limit is 100. Exceeding 100 will result in an error.
@property (nonatomic, assign) unsigned int count;

@end

/// Configuration for downloading media files.
///
/// Description: Configuration class for media file downloads.
@interface ZIMMediaDownloadConfig : NSObject

/// Detailed description: The index of the array where a file in the download multiple message is located.
@property (nonatomic, assign) unsigned int messageInfoIndex;

@end

/// (Empty Class) Configurations related to editing messages.
///
/// Description: (Empty Class) Configurations related to editing messages.
@interface ZIMMessageEditConfig : NSObject

@end

/// (Empty Class) Configurations related to cancel sending messages.
///
/// Description: (Empty Class) Configurations related to cancel sending messages.
@interface ZIMSendingMessageCancelConfig : NSObject

@end

/// Pinning message configuration
///
/// Description: Pin configurations related to messages.
@interface ZIMMessagePinConfig : NSObject

/// When the number of pinned messages exceeds the limit, replacing older pinned messages in the pinned list during the next pin operation is not allowed. The default value is [NO].
@property (nonatomic, assign) BOOL disableAutoReplace;

@end

/// Tips message additional information.
///
/// Description: Tips message additional information.
@interface ZIMTipsMessageChangeInfo : NSObject

/// Tips message additional information type.
@property (nonatomic, assign) ZIMTipsMessageChangeInfoType type;

@end

@class ZIMGroupMuteInfo;
/// Tips Additional information about change events related to the message group.
///
/// Description: Tips Additional information about change events related to the message group.
@interface ZIMTipsMessageGroupChangeInfo : ZIMTipsMessageChangeInfo

/// If there are multiple changes in the group name, group avatar, and group announcement, you need to know which ones have changed based on the value of this field. Among them, 0b0001 is the group name, 0b0010 is the group notice, and 0b0100 is the group avatar.
@property (nonatomic, assign) ZIMGroupDataFlag groupDataFlag;

/// If the group name is changed, the changed value will be displayed here.
@property (nonatomic, copy) NSString *groupName;

/// If the group notice is changed, the changed value will be displayed here.
@property (nonatomic, copy) NSString *groupNotice;

/// If the group avatar url is changed, the changed value will be displayed here.
@property (nonatomic, copy) NSString *groupAvatarUrl;

/// If the group mute info is changed, the changed value will be displayed here.
@property (nonatomic, strong, nullable) ZIMGroupMuteInfo *groupMutedInfo;

@end

@class ZIMGroupMemberSimpleInfo;
/// Tips Additional information about change events related to the message group member.
///
/// Description: Tips Additional information about change events related to the message group member.
@interface ZIMTipsMessageGroupMemberChangeInfo : ZIMTipsMessageChangeInfo

/// If a group member's role changes, the changed role will be displayed here.
@property (nonatomic, assign) int memberRole;

/// If the group member's muting expired time changes, the new muting expired time will be displayed here.
@property (nonatomic, assign) long long muteExpiredTime;

/// Detailed description: tips message generated when the original group owner leaves the group and causes a change in the group owner. This field is true and indicates a newly created group owner.
@property (nonatomic, strong, nullable) ZIMGroupMemberSimpleInfo *groupNewOwner;

@end

/// Tips Additional information about change events related to the message pinned or unpined.
///
/// Description: Tips Additional information about change events related to the message pinned or unpined.
@interface ZIMTipsMessagePinStatusChangeInfo : ZIMTipsMessageChangeInfo

/// Describes whether the current operation is a pin operation or an unpin operation.
@property (nonatomic, assign) BOOL isPinned;

@end

/// Notification of the message pinned status changed.
///
/// Description: When a message in a conversation is successfully pinned or unpinned and a notification is raised, this structure can be used to obtain the operated message and its current pinned status.
@interface ZIMMessagePinStatusChangeInfo : NSObject

/// Message pin status
@property (nonatomic, assign) ZIMMessagePinStatus pinStatus;

/// The message object whose pin status changed.
@property (nonatomic, strong) ZIMMessage *message;

@end

/// Clear cache configuration.
///
/// Description: Clear cache configuration.
@interface ZIMFileCacheClearConfig : NSObject

/// Expiration stamp of cache cleanup.
@property (nonatomic, assign) long long endTime;

@end

/// Query cache configuration.
///
/// Description: Query cache configuration.
@interface ZIMFileCacheQueryConfig : NSObject

/// Example Query the expiration timestamp of the cache.
@property (nonatomic, assign) long long endTime;

@end

/// File cache information.
///
/// Description: Detailed description: File cache information.
@interface ZIMFileCacheInfo : NSObject

/// Total file size in bytes (B).
@property (nonatomic, assign) unsigned long long totalFileSize;

@end

/// message reaction change information.
///
/// Description: A class that describes reaction change information.
@interface ZIMMessageReactionChangeInfo : NSObject

/// Description: The message object containing updated reaction information, which can be used to directly replace the old data held by the developer.
@property (nonatomic, strong) ZIMMessage *message;

/// Description: A list of user reaction operation changes under the current message.
@property (nonatomic, strong) NSArray<ZIMMessageReactionUserChangeInfo *> *userChangeInfoList;

@end

/// The specific content of a conversation.
///
/// Description: The specific content of a conversation.
@interface ZIMConversation : NSObject

/// The conversation ID.
@property (nonatomic, copy) NSString *conversationID;

/// The conversation type.
@property (nonatomic, assign) ZIMConversationType type;

/// The conversationName, which is the same as the groupName/userName value corresponding to the conversation.
@property (nonatomic, copy) NSString *conversationName;

/// The conversation avatar URL. The avatar URL of a one-to-one conversation is the same as the user's avatar URL, and the avatar URL of a group conversation is the same as the group's avatar URL.
@property (nonatomic, copy) NSString *conversationAvatarUrl;

/// The conversation alias. After a friend alias is set through [updateFriendAlias:userID:callback:], this property is updated accordingly for the corresponding one-to-one conversation. After a group alias is set through [updateGroupAlias:groupID:callback:], this property is updated accordingly for the corresponding group conversation.
@property (nonatomic, copy) NSString *conversationAlias;

/// The conversation notification status.
@property (nonatomic, assign) ZIMConversationNotificationStatus notificationStatus;

/// The unread message count of the conversation.
@property (nonatomic, assign) unsigned int unreadMessageCount;

/// The last message.
@property (nonatomic, strong, nullable) ZIMMessage *lastMessage;

/// Used to describe the order of messages in the conversation. A larger orderKey indicates a newer message.
@property (nonatomic, assign) long long orderKey;

/// Whether the conversation is pinned to the top.
@property (nonatomic, assign) BOOL isPinned;

/// The timestamp when the conversation was pinned to the top.
@property (nonatomic, assign) long long pinnedTime;

/// This array contains records when the current user is mentioned or when all users are mentioned in a message within the conversation.
@property (nonatomic, strong) NSArray<ZIMMessageMentionedInfo *> *mentionedInfoList;

/// The conversation draft. After a draft is set for the conversation, the conversation contains this property.
@property (nonatomic, copy) NSString *draft;

/// Describes all existing marks of the conversation.
@property (nonatomic, strong) NSArray<NSNumber *> *marks;

/// The sequence number up to which messages in the conversation have been read.
@property (nonatomic, assign) long long readMessageSeq;

/// Whether the conversation is in an unavailable state.
@property (nonatomic, assign) BOOL isConversationDisabled;

/// The expiration time of the conversation mute.
@property (nonatomic, assign) long long selfMutedExpiredTime;

/// The duration of timed messages.
@property (nonatomic, assign) int messageDestructDuration;

/// The ID associated with the conversation. When the conversation type is [ZIMConversationTypePeer], this value is the user ID of the other participant in the one-on-one conversation; when the conversation type is [ZIMConversationTypeCommunityChannel], this value is the communityID of the community to which the current channel conversation belongs.
@property (nonatomic, copy) NSString *relatedID;

/// The extra data of the conversation. A custom JSON string maintained by the business side. An empty string means the conversation has no extra data.
@property (nonatomic, copy) NSString *extendedData;

@end

/// Conversation base information
///
/// Description: The base content of the session.
@interface ZIMConversationBaseInfo : NSObject

/// Conversation ID. For single chat, the conversation ID is the other user ID. For group chat, the conversation ID is the group ID.
@property (nonatomic, copy) NSString *conversationID;

/// Conversation type
@property (nonatomic, assign) ZIMConversationType conversationType;

@end

/// Conversation extra data.
///
/// Description: The extra data to be set for a single conversation.
@interface ZIMConversationExtendedData : NSObject

/// Conversation ID. For single chat, the conversation ID is the other user ID. For group chat, the conversation ID is the group ID.
@property (nonatomic, copy) NSString *conversationID;

/// Conversation type
@property (nonatomic, assign) ZIMConversationType conversationType;

/// The extra data of the conversation. A custom JSON string maintained by the business side. An empty string deletes the extra data of this conversation.
@property (nonatomic, copy) NSString *extendedData;

@end

/// Group session object, extend from ZIMGroupConversation.
///
/// Description: Group session object, extend from ZIMGroupConversation.
///
/// @deprecated Deprecated since 3.0.0. Use the [isConversationDisabled] and [selfMutedExpiredTime] properties in the [ZIMConversation *] class instead.
DEPRECATED_ATTRIBUTE
@interface ZIMGroupConversation : ZIMConversation

/// Whether the group session is unavailable.
@property (nonatomic, assign) BOOL isDisabled;

/// The expiration date of the group gag.
@property (nonatomic, assign) long long mutedExpiredTime;

@end

/// Query the relevant configuration of the session.
///
/// Description: Configurable information when querying a session.
@interface ZIMConversationQueryConfig : NSObject

/// Session that needs to be queried.
@property (nonatomic, strong, nullable) ZIMConversation *nextConversation;

/// The number of sessions to query.
@property (nonatomic, assign) unsigned int count;

@end

/// Search filters related to the conversation.
///
/// Description: Configurable filter options when querying conversation list.
@interface ZIMConversationFilterOption : NSObject

/// Conversation type list
@property (nonatomic, strong) NSArray<NSNumber *> *conversationTypes;

/// Conversation mark list
@property (nonatomic, strong) NSArray<NSNumber *> *marks;

/// Whether to query only unread conversations
@property (nonatomic, assign) BOOL isOnlyUnreadConversation;

/// Conversation pinned filter
@property (nonatomic, assign) ZIMConversationPinnedFilter pinnedFilter;

@end

/// Search filters related to the conversation total unread message count.
///
/// Description: Configurable filter options when querying conversation total unread message count.
@interface ZIMConversationTotalUnreadMessageCountQueryConfig : NSObject

/// Conversation type list
@property (nonatomic, strong) NSArray<NSNumber *> *conversationTypes;

/// Conversation mark list
@property (nonatomic, strong) NSArray<NSNumber *> *marks;

@end

/// Conversation delete configuration
///
/// Description: Delete the related configuration of the session.
@interface ZIMConversationDeleteConfig : NSObject

/// Whether to delete server conversations at the same time
@property (nonatomic, assign) BOOL isAlsoDeleteServerConversation;

@end

/// Delete all session notification information.
///
/// Description: Delete all session notification information.
@interface ZIMConversationsAllDeletedInfo : NSObject

/// Number of sessions that were deleted.
@property (nonatomic, assign) unsigned int count;

@end

/// Conversation change information
///
/// Description: Contains information after session changes.
@interface ZIMConversationChangeInfo : NSObject

/// @deprecated Conversation change event
@property (nonatomic, assign) ZIMConversationEvent event DEPRECATED_ATTRIBUTE;

/// Conversation change action
@property (nonatomic, assign) ZIMConversationListChangeAction action;

/// Changed conversation
@property (nonatomic, strong) ZIMConversation *conversation;

@end

/// Conversation search configuration.
///
/// Description: Conversation search configuration.
@interface ZIMConversationSearchConfig : NSObject

/// Conversation search mode.
@property (nonatomic, assign) ZIMConversationSearchMode mode;

/// Pagination token, fill in 0 initially, and then fill in the nextFlag returned from the callback to retrieve data for the next page.
@property (nonatomic, assign) unsigned int nextFlag;

/// The number of messages that can be retrieved in one search. It is recommended to be less than 20 to reduce performance overhead.
@property (nonatomic, assign) unsigned int totalConversationCount;

/// Search keywords, supports up to 5. Otherwise, an error will occur. For example, if you pass in '1' and '2', the search results will only display conversations that contain both '1' and '2' keywords in the messages.
@property (nonatomic, strong) NSArray<NSString *> *keywords;

/// The number of local messages that can be retrieved for a single conversation in one search. It is recommended to be less than 10 to reduce performance overhead.
@property (nonatomic, assign) unsigned int conversationMessageCount;

/// Message types, can be used to specify message types. Support passing in multiple types.
@property (nonatomic, strong) NSArray<NSNumber *> *messageTypes;

/// The subtypes of custom messages have a value range of [0,200]. Developers can use this range to search for specific custom types.
@property (nonatomic, strong) NSArray<NSNumber *> *subMessageTypes;

/// Send user ID, supports up to 5. For example, if you pass in zego2023, the search results will only display conversations where messages have been sent by the user zego2023.
@property (nonatomic, strong) NSArray<NSString *> *senderUserIDs;

/// The starting point of the search, in milliseconds, with a default value of 0. The format is UTC timestamp.
@property (nonatomic, assign) long long startTime;

/// The ending point of the search, which must be greater than the startTime, in milliseconds. The default value is 0 and the format is UTC timestamp.
@property (nonatomic, assign) long long endTime;

@end

/// Conversation search result
///
/// Description: Information class for conversation search results.
@interface ZIMConversationSearchInfo : NSObject

/// The conversation ID of the local message to be search.
@property (nonatomic, copy) NSString *conversationID;

/// conversation type.
@property (nonatomic, assign) ZIMConversationType conversationType;

/// Conversation object.
@property (nonatomic, strong) ZIMConversation *conversation;

/// Total message count.
@property (nonatomic, assign) unsigned int totalMessageCount;

/// Search results of messages.
@property (nonatomic, strong) NSArray<ZIMMessage *> *messageList;

@end

/// Room information object.
///
/// Description: Identifies a unique room.
@interface ZIMRoomInfo : NSObject

/// Room ID.  a string with a maximum length of 128 bytes.  It is customized by the developer and supports only digits, English characters, ~, and  '!', '#', '$', '%', '&', '(', ')', '+', '-', ':', ';', '<', '=', '.', '>', '?', '@', '[', ']', '^', '_', '{', '}', '|', '~'.
@property (nonatomic, copy) NSString *roomID;

/// Room name, It is customized by the developer .a string with a maximum length of 64 bytes or less.
@property (nonatomic, copy) NSString *roomName;

@end

/// The room details object.
///
/// Description: Identifies the detailed information of a room.
@interface ZIMRoomFullInfo : NSObject

/// Room base information
@property (nonatomic, strong) ZIMRoomInfo *baseInfo;

@end

/// Room user information.
///
/// Description: A class describing room user.
@interface ZIMRoomMemberInfo : ZIMUserInfo

@end

/// Configuration for querying room member.
///
/// Description: When querying member, you need to configure this object.
@interface ZIMRoomMemberQueryConfig : NSObject

/// The flag of the paging query. For the first query, set this field to an empty string. If the 'nextFlag' field of the callback is not an empty string, it needs to be set here to continue the query on the next page.
@property (nonatomic, copy) NSString *nextFlag;

/// How many messages are retrieved in one query.
@property (nonatomic, assign) unsigned int count;

@end

/// Room advanced configuration
///
/// Description: Room‘s advanced config.
@interface ZIMRoomAdvancedConfig : NSObject

/// Room attributes of a room.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *roomAttributes;

/// Room destruction time delayed, the unit is seconds. The maximum room destroy delay time is 3 hours.
@property (nonatomic, assign) unsigned int roomDestroyDelayTime;

@end

/// The behavior attribute set by the room attribute.
///
/// Description: The behavior attribute set by the room attribute.
@interface ZIMRoomAttributesSetConfig : NSObject

/// Whether the operation is mandatory, that is, the property of the room whose owner is another user can be modified.
@property (nonatomic, assign) BOOL isForce;

/// Room attributes are automatically deleted after the owner leaves the room.
@property (nonatomic, assign) BOOL isDeleteAfterOwnerLeft;

/// Whether to update the owner of the room attribute involved.
@property (nonatomic, assign) BOOL isUpdateOwner;

@end

/// The behavior attribute set by the room attribute.
///
/// Description: The behavior attribute set by the room attribute.
@interface ZIMRoomAttributesBatchOperationConfig : NSObject

/// Whether the operation is mandatory, that is, the property of the room whose owner is another user can be modified.
@property (nonatomic, assign) BOOL isForce;

/// Room attributes are automatically deleted after the owner leaves the room.
@property (nonatomic, assign) BOOL isDeleteAfterOwnerLeft;

/// Whether to update the owner of the room attribute involved.
@property (nonatomic, assign) BOOL isUpdateOwner;

@end

/// The behavior attribute set by the room attribute.
///
/// Description: The behavior attribute set by the room attribute.
@interface ZIMRoomAttributesDeleteConfig : NSObject

/// Whether the operation is mandatory, that is, the property of the room whose owner is another user can be deleted.
@property (nonatomic, assign) BOOL isForce;

@end

/// Room attribute update information
///
/// Description: Notice of Room Attribute Change.
@interface ZIMRoomAttributesUpdateInfo : NSObject

/// Behavioral information of room attribute change notification.
@property (nonatomic, assign) ZIMRoomAttributesUpdateAction action;

/// Room attributes.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *roomAttributes;

@end

/// Room user attribute information.
///
/// Description: Detail description: A class describing room user attributes, including UserID and its corresponding attributes.
@interface ZIMRoomMemberAttributesInfo : NSObject

/// Detail description: User ID.
@property (nonatomic, copy) NSString *userID;

/// Detailed description: room user attributes.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *attributes;

@end

/// Room user attribute operation information.
///
/// Description: Detail description: room user attribute operation information, including attributes of successful operation and keys of failure.
@interface ZIMRoomMemberAttributesOperatedInfo : NSObject

/// Detailed description: room user attribute information.
@property (nonatomic, strong) ZIMRoomMemberAttributesInfo *attributesInfo;

/// Detail description: The key of the room user attribute operation failure.
@property (nonatomic, strong) NSArray<NSString *> *errorKeys;

@end

/// Room user attribute update information.
///
/// Description: Detailed description: Room user attribute update information.
@interface ZIMRoomMemberAttributesUpdateInfo : NSObject

/// Detailed description: room user attributes.
@property (nonatomic, strong) ZIMRoomMemberAttributesInfo *attributesInfo;

@end

/// Room user property settings configuration.
///
/// Description: room user attribute setting configuration, including configurable whether to retain user attributes after the user leaves, etc.
/// Use cases: When setting room user attributes, developers can choose to use them according to their actual application scenarios.
@interface ZIMRoomMemberAttributesSetConfig : NSObject

/// Default: true.
@property (nonatomic, assign) BOOL isDeleteAfterOwnerLeft;

@end

/// Room member attribute query configuration
///
/// Description: Detailed description: room user attribute query configuration.
@interface ZIMRoomMemberAttributesQueryConfig : NSObject

/// Detail description: Query anchor for room user properties.
@property (nonatomic, copy) NSString *nextFlag;

/// count.
@property (nonatomic, assign) unsigned int count;

@end

/// Room operation information.
///
/// Description: Detailed description: Room operation information.
@interface ZIMRoomOperatedInfo : NSObject

/// Detail description: UserID of the operator.
@property (nonatomic, copy) NSString *userID;

@end

/// group information.
///
/// Description: group information.
@interface ZIMGroupInfo : NSObject

/// groupID.
@property (nonatomic, copy) NSString *groupID;

/// Group name.
@property (nonatomic, copy) NSString *groupName;

/// Use Limit: the maximum number of characters is 500 bytes. There is no limit on special characters.
@property (nonatomic, copy) NSString *groupAvatarUrl;

@end

/// Group mute information.
///
/// Description: Group mute information.
@interface ZIMGroupMuteInfo : NSObject

/// Group mute mode.
@property (nonatomic, assign) ZIMGroupMuteMode mode;

/// Group mute expiration time, measured in seconds. When it's 0, there is no mute; when it's -1, it means permanent mute.
@property (nonatomic, assign) long long expiredTime;

/// Detail description: Role list muted in the group.
@property (nonatomic, strong) NSArray<NSNumber *> *roles;

@end

/// Verification mode for joining the group.
///
/// Description: Group verification information class, describing the group entry verification mode.
@interface ZIMGroupVerifyInfo : NSObject

/// Verification mode for joining the group.
@property (nonatomic, assign) ZIMGroupJoinMode joinMode;

/// Verification mode for invite to the group.
@property (nonatomic, assign) ZIMGroupInviteMode inviteMode;

/// Verification mode for being invited to the group.
@property (nonatomic, assign) ZIMGroupBeInviteMode beInviteMode;

@end

/// complete group information.
///
/// Description: complete group information.
@interface ZIMGroupFullInfo : NSObject

/// basic group information.
@property (nonatomic, strong) ZIMGroupInfo *baseInfo;

/// Group of announcement.
@property (nonatomic, copy) NSString *groupNotice;

/// group properties.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *groupAttributes;

/// the group alias defined by user, which is  visible only to that user.
@property (nonatomic, copy) NSString *groupAlias;

/// group message notification status.
@property (nonatomic, assign) ZIMGroupMessageNotificationStatus notificationStatus;

/// Group mute info.
@property (nonatomic, strong) ZIMGroupMuteInfo *mutedInfo;

/// The timestamp of the server when the group was created.
@property (nonatomic, assign) long long createTime;

/// The maximum number of group members.
@property (nonatomic, assign) unsigned int maxMemberCount;

/// Verification mode for joining the group.
@property (nonatomic, strong) ZIMGroupVerifyInfo *verifyInfo;

@end

/// complete group information for group list.
///
/// Description: complete group information for group list.
@interface ZIMGroup : NSObject

/// basic group information.
@property (nonatomic, strong) ZIMGroupInfo *baseInfo;

/// the group alias defined by user, which is  visible only to that user.
@property (nonatomic, copy) NSString *groupAlias;

/// group message notification status.
@property (nonatomic, assign) ZIMGroupMessageNotificationStatus notificationStatus;

@end

/// Group member simple information.
///
/// Description: Simple information class for group members.
@interface ZIMGroupMemberSimpleInfo : ZIMUserInfo

/// Group member nickname.
@property (nonatomic, copy) NSString *memberNickname;

/// group role.
@property (nonatomic, assign) ZIMGroupMemberRole memberRole;

@end

/// Information about group members when they join the group.
///
/// Description: Information class for a user entering a group.
@interface ZIMGroupEnterInfo : NSObject

/// The timestamp of the server when joining the group.
@property (nonatomic, assign) long long enterTime;

/// Group entry type.
@property (nonatomic, assign) ZIMGroupEnterType enterType;

/// Group entry type.
@property (nonatomic, strong, nullable) ZIMGroupMemberSimpleInfo *operatedUser;

@end

/// Group member information.
///
/// Description: Group member information.
@interface ZIMGroupMemberInfo : ZIMUserInfo

/// Group member nickname.
@property (nonatomic, copy) NSString *memberNickname;

/// group role.
@property (nonatomic, assign) ZIMGroupMemberRole memberRole;

/// Group member's mute expiration time. When it's 0, it means no mute; when it's -1, it means permanent mute.
@property (nonatomic, assign) long long muteExpiredTime;

/// Information about group members when they join the group.
@property (nonatomic, strong) ZIMGroupEnterInfo *groupEnterInfo;

@end

/// The group causes the event to change the operator's information.
///
/// Description: The group causes the event to change the operator's information.
@interface ZIMGroupOperatedInfo : NSObject

/// The operator's user ID.
@property (nonatomic, copy) NSString *userID;

/// The operator's username.
@property (nonatomic, copy) NSString *userName;

/// The operator's group member nickname.
@property (nonatomic, copy) NSString *memberNickname;

/// The operator's group member role.
@property (nonatomic, assign) ZIMGroupMemberRole memberRole;

@end

/// group member query configuration.
///
/// Description: group member query configuration.
@interface ZIMGroupMemberQueryConfig : NSObject

/// nextFlag.
@property (nonatomic, assign) unsigned int nextFlag;

/// count. Quantity, upper limit is 100, over 100 will be treated as 100.
@property (nonatomic, assign) unsigned int count;

@end

/// Group advanced configuration.
///
/// Description: Group advanced configuration.
@interface ZIMGroupAdvancedConfig : NSObject

/// group notice.
@property (nonatomic, copy) NSString *groupNotice;

/// Group properties, up to 10 can be configured..
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *groupAttributes;

/// The maximum number of group members.
@property (nonatomic, assign) unsigned int maxMemberCount;

/// Verification mode for joining the group.
@property (nonatomic, assign) ZIMGroupJoinMode joinMode;

/// Verification mode for invite to the group.
@property (nonatomic, assign) ZIMGroupInviteMode inviteMode;

/// Verification mode for being invited to the group.
@property (nonatomic, assign) ZIMGroupBeInviteMode beInviteMode;

@end

/// Group attribute update information.
///
/// Description: Group attribute update information.
@interface ZIMGroupAttributesUpdateInfo : NSObject

/// Group attribute update action.
@property (nonatomic, assign) ZIMGroupAttributesUpdateAction action;

/// group properties.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *groupAttributes;

@end

/// Group message receipt read/unread member query configuration.
///
/// Description: Group message receipt read/unread member query configuration.
///
/// @deprecated This class was deprecated in 3.1.0. Please use [ZIMGroupMessageReceiptMemberListQueryConfig *] instead.
DEPRECATED_ATTRIBUTE
@interface ZIMGroupMessageReceiptMemberQueryConfig : NSObject

/// The pagination cursor. Set to 0 for the first query, then use the nextFlag from the [ZIMGroupMessageReceiptMemberListQueriedCallback] callback for subsequent pages.
@property (nonatomic, assign) unsigned int nextFlag;

/// The number of group members to query.
@property (nonatomic, assign) unsigned int count;

@end

/// Group message receipt member query configuration.
@interface ZIMGroupMessageReceiptMemberListQueryConfig : NSObject

/// The pagination cursor. Set to 0 for the first query, then use the nextFlag from the [ZIMGroupMessageReceiptMemberListQueriedCallback] callback for subsequent pages.
@property (nonatomic, assign) unsigned int nextFlag;

/// Filter type for the receipt member list to query.
@property (nonatomic, assign) ZIMMessageReceiptFilterType filterType;

@end

/// Group search configuration.
///
/// Description: Group search configuration.
@interface ZIMGroupSearchConfig : NSObject

/// The flag used to search groups.
@property (nonatomic, assign) unsigned int nextFlag;

/// count.
@property (nonatomic, assign) unsigned int count;

/// Search keywords. For example: passing in '1' and '2' will make the search results only show groups whose group names contain both keywords '1' and '2'.
@property (nonatomic, strong) NSArray<NSString *> *keywords;

/// Whether the search scope includes group member user names. Default is false.
@property (nonatomic, assign) BOOL isAlsoMatchGroupMemberUserName;

/// Whether the search scope includes group member user nicknames. Default is false.
@property (nonatomic, assign) BOOL isAlsoMatchGroupMemberNickname;

@end

/// Group search info.
///
/// Description: Group search info.
@interface ZIMGroupSearchInfo : NSObject

/// group info.
@property (nonatomic, strong) ZIMGroupInfo *groupInfo;

/// Group member information.
@property (nonatomic, strong) NSArray<ZIMGroupMemberInfo *> *userList;

@end

/// group member search configuration.
///
/// Description: group member search configuration.
@interface ZIMGroupMemberSearchConfig : NSObject

/// The flag for querying, fill in 0 when calling the interface for the first time. When calling the interface again later, fill in the nextFlag returned from the callback to retrieve the remaining data.
@property (nonatomic, assign) unsigned int nextFlag;

/// count.
@property (nonatomic, assign) unsigned int count;

/// Search keywords, up to 5 keywords are supported, otherwise an error will be reported. For example: passing in '1' and '2' will make the search results only show group members whose names contain both keywords '1' and '2'.
@property (nonatomic, strong) NSArray<NSString *> *keywords;

/// Whether the search scope includes group member user nickname. Default is false.
@property (nonatomic, assign) BOOL isAlsoMatchGroupMemberNickname;

@end

/// Group mute configuration.
///
/// Description: Group mute configuration.
@interface ZIMGroupMuteConfig : NSObject

/// Group mute mode.
@property (nonatomic, assign) ZIMGroupMuteMode mode;

/// Group mute duration, the unit is seconds. The value is -1, which means permanent mute. If you need to implement non-permanent mute, the upper limit is 604800 (7 days). If you need to increase it, please contact ZEGO technical support.
@property (nonatomic, assign) int duration;

/// Group role list.
@property (nonatomic, strong) NSArray<NSNumber *> *roles;

@end

/// Group members mute configuration.
///
/// Description: Group members mute configuration.
@interface ZIMGroupMemberMuteConfig : NSObject

/// Group members mute duration, the unit is seconds. The value is -1, which means permanent mute. If you need to implement non-permanent mute, the upper limit is 604800 (7 days). If you need to increase it, please contact ZEGO technical support.
@property (nonatomic, assign) int duration;

@end

/// Group muted member list query configuration.
///
/// Description: Group muted member list query configuration.
@interface ZIMGroupMemberMutedListQueryConfig : NSObject

/// nextFlag.
@property (nonatomic, assign) unsigned long long nextFlag;

/// count.
@property (nonatomic, assign) unsigned int count;

@end

/// Group application information.
///
/// Description: Group application information class, containing details of join or invite applications.
@interface ZIMGroupApplicationInfo : NSObject

/// Group application type.
@property (nonatomic, assign) ZIMGroupApplicationType type;

/// Group application state.
@property (nonatomic, assign) ZIMGroupApplicationState state;

/// Group information for applying to join the group.
@property (nonatomic, strong) ZIMGroupInfo *groupInfo;

/// Detail description: The applicant is the applicant when applying to join, the invitee when applying to invite, and the inviter when applying by invitation.
@property (nonatomic, strong) ZIMUserInfo *applyUser;

/// Group application create time.
@property (nonatomic, assign) long long createTime;

/// Group application status update time.
@property (nonatomic, assign) long long updateTime;

/// The wording of group application information.
@property (nonatomic, copy) NSString *wording;

/// The operator who agrees to join the group application.
@property (nonatomic, strong, nullable) ZIMGroupMemberSimpleInfo *operatedUser;

@end

/// The behavior property of the send group join application setting.
///
/// Description: Configuration class for sending group join applications.
@interface ZIMGroupJoinApplicationSendConfig : NSObject

/// Postscript to the application operation. Size limit: 256 characters.
@property (nonatomic, copy) NSString *wording;

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// The behavior property of the accept group join application setting.
///
/// Description: Configuration class for accepting group join applications.
@interface ZIMGroupJoinApplicationAcceptConfig : NSObject

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// The behavior property of the reject group join application setting.
///
/// Description: Configuration class for rejecting group join applications.
@interface ZIMGroupJoinApplicationRejectConfig : NSObject

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// The behavior property of the send group invite application setting.
///
/// Description: Configuration class for sending group invite applications.
@interface ZIMGroupInviteApplicationSendConfig : NSObject

/// Postscript to the application operation. Size limit: 256 characters.
@property (nonatomic, copy) NSString *wording;

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// The behavior property of the accept group invite application setting.
///
/// Description: Configuration class for accepting group invite applications.
@interface ZIMGroupInviteApplicationAcceptConfig : NSObject

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// The behavior property of the reject group invite application setting.
///
/// Description: Configuration class for rejecting group invite applications.
@interface ZIMGroupInviteApplicationRejectConfig : NSObject

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// Query the group application configuration.
///
/// Description: Through this configuration, you can set the total number of queries and the pagination query.
@interface ZIMGroupApplicationListQueryConfig : NSObject

/// nextFlag.
@property (nonatomic, assign) unsigned int nextFlag;

/// count. It is advised to be no more than 30.
@property (nonatomic, assign) unsigned int count;

@end

/// Query the self group application configuration.
///
/// Description: Through this configuration, you can do the pagination query.
@interface ZIMGroupSelfApplicationListQueryConfig : NSObject

/// nextFlag.
@property (nonatomic, assign) unsigned long long nextFlag;

@end

/// Group list query configuration.
///
/// Description: Configuration class for querying the group list.
@interface ZIMGroupListQueryConfig : NSObject

/// nextFlag.
@property (nonatomic, assign) long long nextFlag;

/// Specify the list of users.
@property (nonatomic, strong) NSArray<NSString *> *userIDs;

@end

/// Call invitation user information.
///
/// Description: Call invitation user information.
@interface ZIMCallUserInfo : NSObject

/// User ID, a string with a maximum length of 32 bytes or less. It is customized by the developer. Only support numbers, English characters and  '!', '#', '$', '%', '&', '(', ')', '+', '-', ':', ';', '<', '=', '.', '>', '?', '@', '[', ']', '^', '_', '{', '}', '|', '~'.
@property (nonatomic, copy) NSString *userID;

/// user status.
@property (nonatomic, assign) ZIMCallUserState state;

/// Call the additional information in user information.
@property (nonatomic, copy) NSString *extendedData;

@end

/// The behavior property of the Send Call Invitation setting.
///
/// Description: The behavior property of the Send Call Invitation setting.
@interface ZIMCallInviteConfig : NSObject

/// The timeout setting of the call invitation, the unit is seconds. The range is  [1, 600].
@property (nonatomic, assign) unsigned int timeout;

/// Call invitation mode configuration.
@property (nonatomic, assign) ZIMCallInvitationMode mode;

/// Extended field, through which the inviter can carry information to the invitee.
@property (nonatomic, copy) NSString *extendedData;

/// If the pass value is true, the system checks whether the call invitation is delivered in this call and subsequent calls.
@property (nonatomic, assign) BOOL enableNotReceivedCheck;

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// Behavior property set by quit a call invitation.
///
/// Description: Behavior property set by quit a call invitation.
@interface ZIMCallingInviteConfig : NSObject

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// Add the behavior attribute of the call invitation setting.<br/>.
///
/// Description: Add the behavior attribute of the call invitation setting.
@interface ZIMCallJoinConfig : NSObject

/// Extended field, through which the inviter can carry information to the invitee.
@property (nonatomic, copy) NSString *extendedData;

@end

/// Behavior property set by quit a call invitation.
///
/// Description: Behavior property set by quit a call invitation.
@interface ZIMCallQuitConfig : NSObject

/// Extended field, through which the inviter can carry information to the invitee.
@property (nonatomic, copy) NSString *extendedData;

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// End the behavior attribute of the call invitation setting.
///
/// Description: End the behavior attribute of the call invitation setting.
@interface ZIMCallEndConfig : NSObject

/// Extended field, through which the inviter can carry information to the invitee.
@property (nonatomic, copy) NSString *extendedData;

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// Behavior property that cancels the call invitation setting.
///
/// Description: Behavior property that cancels the call invitation setting.
@interface ZIMCallCancelConfig : NSObject

/// Extended field, through which the inviter can carry information to the invitee.
@property (nonatomic, copy) NSString *extendedData;

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// Behavior property set by accepting a call invitation.
///
/// Description: Behavior property set by accepting a call invitation.
@interface ZIMCallAcceptConfig : NSObject

/// Extended field, through which the inviter can carry information to the invitee.
@property (nonatomic, copy) NSString *extendedData;

@end

/// This parameter is used to set the configuration item of call invitation rejection.
///
/// Description: This command is used to customize the call invitation when sending invitation rejection.
/// Use cases: You need to pass the configuration item to the interface when invoking the call rejection invitation.
@interface ZIMCallRejectConfig : NSObject

/// Additional fields for attaching custom content when sending a reject invitation.
@property (nonatomic, copy) NSString *extendedData;

@end

/// Call invitation sent message.
///
/// Description: Call invitation sent message.
@interface ZIMCallInvitationSentInfo : NSObject

/// The timeout setting of the call invitation, the unit is seconds.
@property (nonatomic, assign) unsigned int timeout;

/// User id that has not received a call invitation list.
@property (nonatomic, strong) NSArray<ZIMErrorUserInfo *> *errorUserList;

@end

/// Information about callingInvite.
///
/// Description: Information about callingInvite
@interface ZIMCallingInvitationSentInfo : NSObject

/// Error user list.
@property (nonatomic, strong) NSArray<ZIMErrorUserInfo *> *errorUserList;

@end

/// Result of join the call operation.
///
/// Description: Result of join the call operation.
@interface ZIMCallJoinSentInfo : NSObject

/// The pass-through field that comes with invoking the end of the call.
@property (nonatomic, copy) NSString *extendedData;

/// Timestamp of the time when the call invitation was created.
@property (nonatomic, assign) long long createTime;

/// Time stamp of the person join the call invitation.
@property (nonatomic, assign) long long joinTime;

/// List of user information in the current call invitation.
@property (nonatomic, strong) NSArray<ZIMCallUserInfo *> *callUserList;

@end

/// Result of quit the call operation.
///
/// Description: Result of quit the call operation.
@interface ZIMCallQuitSentInfo : NSObject

/// Timestamp of the time when the call invitation was created.
@property (nonatomic, assign) long long createTime;

/// Time stamp of the person accepting the call invitation.
@property (nonatomic, assign) long long acceptTime;

/// The time stamp for me to exit the call.
@property (nonatomic, assign) long long quitTime;

@end

/// Information about ending a call invitation.
///
/// Description: Information class for the result of ending a call invitation.
@interface ZIMCallEndedSentInfo : NSObject

/// Call invites to create a timestamp.
@property (nonatomic, assign) long long createTime;

/// Time stamp of the person accepting the call invitation.
@property (nonatomic, assign) long long acceptTime;

/// Call invitation end time.
@property (nonatomic, assign) long long endTime;

@end

/// Information to accept the call invitation.
///
/// Description: Information to accept the call invitation.
@interface ZIMCallInvitationReceivedInfo : NSObject

/// mode of the call invitation.
@property (nonatomic, assign) ZIMCallInvitationMode mode;

/// The timeout setting of the call invitation, the unit is seconds.
@property (nonatomic, assign) unsigned int timeout;

/// The creator of the call invitation is the same as the userID that calls callInvite.
@property (nonatomic, copy) NSString *caller;

/// Inviter ID.
@property (nonatomic, copy) NSString *inviter;

/// The event stamp when the call invitation was created on the server, accurate to milliseconds.
@property (nonatomic, assign) long long createTime;

/// List of members invited to the call.
@property (nonatomic, strong) NSArray<ZIMCallUserInfo *> *callUserList;

/// Extended field, through which the inviter can carry information to the invitee.
@property (nonatomic, copy) NSString *extendedData;

@end

/// Information to created the call invitation.
///
/// Description: Information to created the call invitation.
@interface ZIMCallInvitationCreatedInfo : NSObject

/// mode of the call invitation.
@property (nonatomic, assign) ZIMCallInvitationMode mode;

/// The creator of the call invitation is the same as the userID that calls callInvite.
@property (nonatomic, copy) NSString *caller;

/// Extended field, through which the inviter can carry information to the invitee.
@property (nonatomic, copy) NSString *extendedData;

/// The timeout setting of the call invitation, the unit is seconds.
@property (nonatomic, assign) unsigned int timeout;

/// The event stamp when the call invitation was created on the server, accurate to milliseconds.
@property (nonatomic, assign) long long createTime;

/// List of members invited to the call.
@property (nonatomic, strong) NSArray<ZIMCallUserInfo *> *callUserList;

@end

/// Cancel the call invitation message.
///
/// Description: Cancel the call invitation message.
@interface ZIMCallInvitationCancelledInfo : NSObject

/// The inviter ID of the call invitation.
@property (nonatomic, copy) NSString *inviter;

/// The call invitation mode.
@property (nonatomic, assign) ZIMCallInvitationMode mode;

/// Extended field, through which the inviter can carry information to the invitee.
@property (nonatomic, copy) NSString *extendedData;

@end

/// Accept the call invitation message.
///
/// Description: Accept the call invitation message.
@interface ZIMCallInvitationAcceptedInfo : NSObject

/// Invitee ID.
@property (nonatomic, copy) NSString *invitee;

/// Extended field, through which the inviter can carry information to the invitee.
@property (nonatomic, copy) NSString *extendedData;

@end

/// Reject the call invitation message.
///
/// Description: Reject the call invitation message.
@interface ZIMCallInvitationRejectedInfo : NSObject

/// Invitee ID.
@property (nonatomic, copy) NSString *invitee;

/// Extended field, through which the inviter can carry information to the invitee.
@property (nonatomic, copy) NSString *extendedData;

@end

/// End the call operation information.
///
/// Description: End the call operation information.
@interface ZIMCallInvitationEndedInfo : NSObject

/// The calling party of the current call.
@property (nonatomic, copy) NSString *caller;

/// End the call operator.
@property (nonatomic, copy) NSString *operatedUserID;

/// The pass-through field that comes with invoking the end of the call.
@property (nonatomic, copy) NSString *extendedData;

/// The mode of the call invitation.
@property (nonatomic, assign) ZIMCallInvitationMode mode;

/// Time stamp of the end of the call, in milliseconds. The format is UTC time stamp.
@property (nonatomic, assign) long long endTime;

@end

/// Information class about timeout notifications.
///
/// Description: Information class about timeout notifications.
@interface ZIMCallInvitationTimeoutInfo : NSObject

/// Call invitation type.
@property (nonatomic, assign) ZIMCallInvitationMode mode;

@end

/// Inquiry the setting attribute of the call invitation list.
///
/// Description: Inquiry the setting attribute of the call invitation list
@interface ZIMCallInvitationQueryConfig : NSObject

/// The query number is limited to up to 100.
@property (nonatomic, assign) unsigned int count;

/// The flag of the query list.No padding is required for the first query. After the query, callback will return a nextFlag, which can be filled in the next query to continue the query based on the last query.
@property (nonatomic, assign) long long nextFlag;

@end

/// Call invitation information.
///
/// Description: Call invitation information.
@interface ZIMCallInfo : NSObject

/// Call invite ID.
@property (nonatomic, copy) NSString *callID;

/// Call invitation initiator ID.
@property (nonatomic, copy) NSString *caller;

/// The inviter ID of the call invitation.
@property (nonatomic, copy) NSString *inviter;

/// Call invites to create a timestamp.
@property (nonatomic, assign) long long createTime;

/// Call invitation end time.
@property (nonatomic, assign) long long endTime;

/// Call invitation status.
@property (nonatomic, assign) ZIMCallState state;

/// Call invitation mode.
@property (nonatomic, assign) ZIMCallInvitationMode mode;

/// Create a call invitation additional information.
@property (nonatomic, copy) NSString *extendedData;

/// The list of call member.
@property (nonatomic, strong) NSArray<ZIMCallUserInfo *> *callUserList;

@end

/// Call member status change information.
///
/// Description: Call member status change information.
@interface ZIMCallUserStateChangeInfo : NSObject

/// List of call members whose status changes.
@property (nonatomic, strong) NSArray<ZIMCallUserInfo *> *callUserList;

@end

/// Query the blacklist configuration.
///
/// Description: Through this configuration, you can set the total number of queries and the pagination query.
@interface ZIMBlacklistQueryConfig : NSObject

/// nextFlag.
@property (nonatomic, assign) unsigned int nextFlag;

/// count.
@property (nonatomic, assign) unsigned int count;

@end

/// The behavior property of the Add Friend setting.
///
/// Description: The behavior property of the Add Friend setting.
@interface ZIMFriendAddConfig : NSObject

/// Alias of friend.
@property (nonatomic, copy) NSString *friendAlias;

/// Friend attributes. Up to 5 can be set. The key of the attribute can only be selected from k0 to k4.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *friendAttributes;

/// Add a friend postscript.
@property (nonatomic, copy) NSString *wording;

@end

/// The behavior property of the Delete Friend setting.
///
/// Description: The behavior property of the Delete Friend setting.
@interface ZIMFriendDeleteConfig : NSObject

/// Delete type.
@property (nonatomic, assign) ZIMFriendDeleteType type;

@end

/// Query the configuration of the friend list.
///
/// Description: Query the configuration of the friend list.
@interface ZIMFriendListQueryConfig : NSObject

/// The index of the current query anchor point.
@property (nonatomic, assign) unsigned int nextFlag;

/// Total number of current queries.
@property (nonatomic, assign) unsigned int count;

@end

/// Friend search configuration.
///
/// Description: Configuration class for searching friends.
@interface ZIMFriendSearchConfig : NSObject

/// nextFlag.
@property (nonatomic, assign) unsigned int nextFlag;

/// count.
@property (nonatomic, assign) unsigned int count;

/// Search keywords, supports up to 5. Otherwise, an error will occur. For example, if you pass in '1' and '2', the search results will only display conversations that contain both '1' and '2' keywords in the messages.
@property (nonatomic, strong) NSArray<NSString *> *keywords;

/// Whether to match friend aliases.
@property (nonatomic, assign) BOOL isAlsoMatchFriendAlias;

@end

/// Check the behavior properties of friend relationships.
///
/// Description: Check the behavior properties of friend relationships.
@interface ZIMFriendRelationCheckConfig : NSObject

/// Check type.
@property (nonatomic, assign) ZIMFriendRelationCheckType type;

@end

/// Friend relationship information.
///
/// Description: Detailed description: Friend relationship information.
@interface ZIMFriendRelationInfo : NSObject

/// Friend relationship type.
@property (nonatomic, assign) ZIMUserRelationType type;

/// user ID.
@property (nonatomic, copy) NSString *userID;

@end

/// Friend information.
///
/// Description: Detailed description: Friend information.
@interface ZIMFriendInfo : ZIMUserInfo

/// The alias of friend.
@property (nonatomic, copy) NSString *friendAlias;

/// Friend attributes. Up to 5 can be set. The key of the attribute can only be selected from k0 to k4.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *friendAttributes;

/// Friend add time.
@property (nonatomic, assign) long long createTime;

/// Add a friend postscript.
@property (nonatomic, copy) NSString *wording;

@end

/// The behavior property of the Send Friend Application setting.
///
/// Description: The behavior property of the Send Friend Application setting.
@interface ZIMFriendApplicationSendConfig : NSObject

/// Add a friend postscript.
@property (nonatomic, copy) NSString *wording;

/// Alias of friend.
@property (nonatomic, copy) NSString *friendAlias;

/// Friend attributes. Up to 5 can be set. The key of the attribute can only be selected from k0 to k4.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *friendAttributes;

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// Behavior attributes for accepting friend requests.
///
/// Description: Behavior attributes for accepting friend requests.
@interface ZIMFriendApplicationAcceptConfig : NSObject

/// friend alias.
@property (nonatomic, copy) NSString *friendAlias;

/// friend attributes.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *friendAttributes;

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// Behavior attributes for rejecting friend application.
///
/// Description: Behavior attributes for rejecting friend application.
@interface ZIMFriendApplicationRejectConfig : NSObject

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// Query the configuration of the friend application list.
///
/// Description: Query the configuration of the friend application list.
@interface ZIMFriendApplicationListQueryConfig : NSObject

/// The index of the current query anchor point.
@property (nonatomic, assign) unsigned int nextFlag;

/// Total number of current queries.
@property (nonatomic, assign) unsigned int count;

@end

/// Friend application information.
///
/// Description: Detailed description: Friend application information.
@interface ZIMFriendApplicationInfo : NSObject

/// Friend application type.
@property (nonatomic, assign) ZIMFriendApplicationType type;

/// Friend application state.
@property (nonatomic, assign) ZIMFriendApplicationState state;

/// Detail description: If you are the applicant, here is the respondent information; if you are the respondent, here is the applicant information;.
@property (nonatomic, strong) ZIMUserInfo *applyUser;

/// The wording of friend application information.
@property (nonatomic, copy) NSString *wording;

/// Friend add time.
@property (nonatomic, assign) long long createTime;

/// Friend application status update time.
@property (nonatomic, assign) long long updateTime;

@end

/// Basic community information.
///
/// Description: Community basic information class.
@interface ZIMCommunityInfo : NSObject

/// The community ID.
@property (nonatomic, copy) NSString *communityID;

/// The community name.
@property (nonatomic, copy) NSString *communityName;

/// The URL of the community avatar.
@property (nonatomic, copy) NSString *communityAvatarUrl;

@end

/// Community object.
///
/// Description: Community information class, containing basic attributes of a community.
@interface ZIMCommunity : NSObject

/// The basic information of the community.
@property (nonatomic, strong) ZIMCommunityInfo *baseInfo;

/// The total unread message count across all channels.
@property (nonatomic, assign) unsigned int totalUnreadMessageCount;

@end

/// Community visitor verification information.
///
/// Description: Community visitor verification information class, containing the message fetch count and time duration for visitors.
@interface ZIMCommunityVisitorAccessInfo : NSObject

/// The number of messages that visitors can fetch.
@property (nonatomic, assign) unsigned int fetchMessageCount;

/// The time duration for visitors to fetch messages, in seconds.
@property (nonatomic, assign) unsigned long long fetchMessageDuration;

@end

/// Verification mode for joining the community.
///
/// Description: Community verification information class, describing the community join verification mode.
@interface ZIMCommunityVerifyInfo : NSObject

/// Verification mode for joining the community.
@property (nonatomic, assign) ZIMCommunityJoinMode joinMode;

@end

/// Full community information.
///
/// Description: Community full information class, containing all attributes of a community.
@interface ZIMCommunityFullInfo : NSObject

/// The basic information of the community.
@property (nonatomic, strong) ZIMCommunityInfo *baseInfo;

/// The community notice.
@property (nonatomic, copy) NSString *communityNotice;

/// The community attributes.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *communityAttributes;

/// The time when the community was created.
@property (nonatomic, assign) long long createTime;

/// The user ID of the community creator.
@property (nonatomic, copy) NSString *creatorUserID;

/// The current number of community members.
@property (nonatomic, assign) unsigned int currentMemberCount;

/// The notification status of the community.
@property (nonatomic, assign) ZIMCommunityMessageNotificationStatus notificationStatus;

/// The community visitor access information.
@property (nonatomic, strong) ZIMCommunityVisitorAccessInfo *visitorAccessInfo;

/// The join verification info of the community.
@property (nonatomic, strong) ZIMCommunityVerifyInfo *verifyInfo;

@end

/// Configuration for creating a community.
///
/// Description: Configuration class for creating a community.
@interface ZIMCommunityCreateConfig : NSObject

/// The community notice to set when creating the community.
@property (nonatomic, copy) NSString *communityNotice;

/// The community attributes to set when creating the community.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *communityAttributes;

/// The join verification mode to set when creating the community. Defaults to anyone can join.
@property (nonatomic, assign) ZIMCommunityJoinMode joinMode;

@end

/// The behavior property of the send community join application setting.
///
/// Description: Configuration class for sending community join applications.
@interface ZIMCommunityJoinApplicationSendConfig : NSObject

/// Postscript to the application operation. Size limit: 256 characters.
@property (nonatomic, copy) NSString *wording;

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// (Empty Class) Configurations related to canceling the community join application.
///
/// Description: (Empty Class) Configurations related to canceling the community join application.
@interface ZIMCommunityJoinApplicationCancelConfig : NSObject

@end

/// Configurations related to accepting the community join application.
///
/// Description: Configuration class for accepting community join applications.
@interface ZIMCommunityJoinApplicationAcceptConfig : NSObject

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// Configurations related to rejecting the community join application.
///
/// Description: Configuration class for rejecting community join applications.
@interface ZIMCommunityJoinApplicationRejectConfig : NSObject

/// Offline push configuration.
@property (nonatomic, strong, nullable) ZIMPushConfig *pushConfig;

@end

/// Community application list query configuration.
///
/// Description: Configuration class for querying the community application list under a specified community, supporting pagination.
@interface ZIMCommunityApplicationListQueryConfig : NSObject

/// The pagination flag for querying the next page, which uses the applyID as the anchor. Pass 0 to query from the latest page, and pass the nextFlag returned by the previous page callback (the applyID of the last application in that page) to query the next page.
@property (nonatomic, assign) long long nextFlag;

@end

/// Community application information.
///
/// Description: Community application information class, containing details of the community join application.
@interface ZIMCommunityApplicationInfo : NSObject

/// The unique ID of the community application.
@property (nonatomic, assign) long long applyID;

/// Community application type.
@property (nonatomic, assign) ZIMCommunityApplicationType type;

/// Community application state.
@property (nonatomic, assign) ZIMCommunityApplicationState state;

/// The community information to apply to join.
@property (nonatomic, strong) ZIMCommunityInfo *communityInfo;

/// The applicant information.
@property (nonatomic, strong) ZIMUserInfo *applyUser;

/// The operator user ID, which is empty when the application is awaiting response.
@property (nonatomic, copy) NSString *operatedUserID;

/// The wording of community application information.
@property (nonatomic, copy) NSString *wording;

/// Community application create time.
@property (nonatomic, assign) long long createTime;

/// Community application status update time.
@property (nonatomic, assign) long long updateTime;

@end

/// Community application change information.
///
/// Description: Community application change information class, describing the addition, deletion, or update of a single application in the community application list.
@interface ZIMCommunityApplicationChangeInfo : NSObject

/// Community application list change action.
@property (nonatomic, assign) ZIMCommunityApplicationListAction action;

/// The changed community application information.
@property (nonatomic, strong) ZIMCommunityApplicationInfo *applicationInfo;

@end

/// Self community application list query configuration.
///
/// Description: Configuration class for querying the community join applications submitted by the current user, supporting pagination.
@interface ZIMCommunitySelfApplicationListQueryConfig : NSObject

/// The pagination flag for querying the next page, which uses the applyID as the anchor. Pass 0 to query from the latest page, and pass the nextFlag returned by the previous page callback (the applyID of the last application in that page) to query the next page.
@property (nonatomic, assign) long long nextFlag;

@end

/// Configuration for querying the community list.
///
/// Description: Configuration class for querying the community list.
@interface ZIMCommunityListQueryConfig : NSObject

/// The pagination flag for querying the next page.
@property (nonatomic, assign) long long nextFlag;

@end

/// Community change information
///
/// Description: Community change information class, describing changes to community attributes.
@interface ZIMCommunityChangeInfo : NSObject

/// Conmmunity change event
@property (nonatomic, assign) ZIMCommunityListChangeAction action;

/// Changed community
@property (nonatomic, strong) ZIMCommunity *community;

@end

/// Community member list query configuration
///
/// Description: Configuration class for querying the community member list.
@interface ZIMCommunityMemberListQueryConfig : NSObject

/// The pagination flag for querying the next page.
@property (nonatomic, assign) long long nextFlag;

/// The channel ID to query members from.
@property (nonatomic, copy) NSString *channelID;

/// Whether to query only muted members.
@property (nonatomic, assign) BOOL isMutedMember;

@end

/// Community full info update information
///
/// Description: Community full information update notification class.
@interface ZIMCommunityFullInfoUpdateInfo : NSObject

/// Changed community full info
@property (nonatomic, strong) ZIMCommunityFullInfo *communityInfo;

@end

/// Community member enter information
///
/// Description: Information class for a member entering a community.
@interface ZIMCommunityMemberEnterInfo : NSObject

/// The time when the member entered the community.
@property (nonatomic, assign) long long enterTime;

/// The type of how the member entered the community.
@property (nonatomic, assign) ZIMCommunityMemberEnterType enterType;

/// The user ID of the operator (e.g., the inviter).
@property (nonatomic, copy) NSString *operatedUserID;

@end

/// Community member mute info
///
/// Description: Community member mute status information class.
@interface ZIMCommunityMemberMuteInfo : NSObject

/// The mute type indicating which level the member is muted at.
@property (nonatomic, assign) ZIMCommunityMemberMuteType muteType;

/// The channel ID of the mute. Empty means muted at the community level.
@property (nonatomic, copy) NSString *channelID;

/// The expiration time of the member's mute.
@property (nonatomic, assign) long long muteExpiredTime;

@end

/// Community member information
///
/// Description: Community member information class.
@interface ZIMCommunityMemberInfo : ZIMUserInfo

/// The role of the community member.
@property (nonatomic, assign) ZIMCommunityMemberRole memberRole;

/// The information about how the member entered the community.
@property (nonatomic, strong) ZIMCommunityMemberEnterInfo *enterInfo;

/// The mute information of the community member.
@property (nonatomic, strong) ZIMCommunityMemberMuteInfo *muteInfo;

@end

/// Community member simple information
///
/// Description: Simple community member information class.
@interface ZIMCommunityMemberSimpleInfo : ZIMUserInfo

/// The role of the community member.
@property (nonatomic, assign) ZIMCommunityMemberRole memberRole;

@end

/// Community member state info change information
///
/// Description: Community member state change information class.
@interface ZIMCommunityMemberStateChangeInfo : NSObject

/// The current state of the community member.
@property (nonatomic, assign) ZIMCommunityMemberChangeState state;

/// The action type of the member state change.
@property (nonatomic, assign) ZIMCommunityMemberChangeAction action;

/// Changed community member simple info
@property (nonatomic, strong) ZIMCommunityMemberSimpleInfo *memberInfo;

@end

/// Community member full info update information
///
/// Description: Community member information update notification class.
@interface ZIMCommunityMemberInfoUpdateInfo : NSObject

/// Changed community member info
@property (nonatomic, strong) ZIMCommunityMemberInfo *memberInfo;

@end

/// Basic community channel information.
///
/// Description: Community channel basic information class.
@interface ZIMCommunityChannelInfo : NSObject

/// The channel ID.
@property (nonatomic, copy) NSString *channelID;

/// The type of the community channel.
@property (nonatomic, assign) ZIMCommunityChannelType channelType;

/// The channel name.
@property (nonatomic, copy) NSString *channelName;

/// The URL of the channel avatar.
@property (nonatomic, copy) NSString *channelAvatarUrl;

/// The ID of the community that the channel belongs to.
@property (nonatomic, copy) NSString *communityID;

@end

/// Community channel mute info
///
/// Description: Community channel mute status information class.
@interface ZIMCommunityChannelMuteInfo : NSObject

/// The mute mode of the community channel.
@property (nonatomic, assign) ZIMCommunityChannelMuteMode mode;

/// The expiration time of the channel mute.
@property (nonatomic, assign) long long expiredTime;

/// The muted roles in the community channel.
@property (nonatomic, strong) NSArray<NSNumber *> *roles;

@end

/// Community channel object.
///
/// Description: Community channel information class, containing basic attributes of a channel.
@interface ZIMCommunityChannel : NSObject

/// The basic information of the community channel.
@property (nonatomic, strong) ZIMCommunityChannelInfo *baseInfo;

/// The conversation ID of the community channel.
@property (nonatomic, copy) NSString *conversationID;

/// The community channel attributes.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *channelAttributes;

/// The notification status of the community channel.
@property (nonatomic, assign) ZIMConversationNotificationStatus notificationStatus;

/// The number of unread messages in the community channel.
@property (nonatomic, assign) unsigned int unreadMessageCount;

/// The last message in the community channel.
@property (nonatomic, strong, nullable) ZIMMessage *lastMessage;

/// The list of mention information in the community channel.
@property (nonatomic, strong) NSArray<ZIMMessageMentionedInfo *> *mentionedInfoList;

/// The expiration time of the local user's mute in the channel.
@property (nonatomic, assign) long long selfMutedExpiredTime;

/// The draft message of the community channel.
@property (nonatomic, copy) NSString *draft;

@end

/// Full community channel information.
///
/// Description: Community channel full information class, containing all attributes of a channel.
@interface ZIMCommunityChannelFullInfo : NSObject

/// The basic information of the community channel.
@property (nonatomic, strong) ZIMCommunityChannelInfo *baseInfo;

/// The time when the channel was created.
@property (nonatomic, assign) long long createTime;

/// The user ID of the channel creator.
@property (nonatomic, copy) NSString *creatorUserID;

/// The community channel notice.
@property (nonatomic, copy) NSString *channelNotice;

/// The community channel attributes.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *channelAttributes;

/// The current number of channel members.
@property (nonatomic, assign) unsigned int currentMemberCount;

/// The mute information of the community channel.
@property (nonatomic, strong) ZIMCommunityChannelMuteInfo *muteInfo;

@end

/// Configuration for creating a community channel.
///
/// Description: Configuration class for creating a community channel.
@interface ZIMCommunityChannelCreateConfig : NSObject

/// The channel notice to set when creating the channel.
@property (nonatomic, copy) NSString *channelNotice;

/// The channel attributes to set when creating the channel.
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *channelAttributes;

@end

/// Configuration for querying the community channel list.
///
/// Description: Configuration class for querying the community channel list.
@interface ZIMCommunityChannelListQueryConfig : NSObject

/// The pagination flag for querying the next page.
@property (nonatomic, assign) long long nextFlag;

@end

/// Community channel change information.
///
/// Description: Community channel change information class, describing changes to channel attributes.
@interface ZIMCommunityChannelChangeInfo : NSObject

/// The action type of the channel list change.
@property (nonatomic, assign) ZIMCommunityChannelListChangeAction action;

/// The changed community channel information.
@property (nonatomic, strong) ZIMCommunityChannel *channel;

@end

/// Community channel full info update information
///
/// Description: Community channel full information update notification class.
@interface ZIMCommunityChannelFullInfoUpdateInfo : NSObject

/// Changed community channel full info
@property (nonatomic, strong) ZIMCommunityChannelFullInfo *channelInfo;

@end

/// Community channel mute configuration
///
/// Description: Configuration class for muting a community channel.
@interface ZIMCommunityChannelMuteConfig : NSObject

/// The mute mode for the community channel.
@property (nonatomic, assign) ZIMCommunityChannelMuteMode mode;

/// The roles to mute. Empty means muting all roles.
@property (nonatomic, strong) NSArray<NSNumber *> *roles;

/// The mute duration in seconds. 0 means unmute.
@property (nonatomic, assign) int duration;

@end

/// Community channel mute configuration
///
/// Description: Configuration class for muting community members.
@interface ZIMCommunityMemberMuteConfig : NSObject

/// The mute duration in seconds. 0 means unmute.
@property (nonatomic, assign) int duration;

/// The channel ID. Leave empty to mute at the community level.
@property (nonatomic, copy) NSString *channelID;

@end

/// The callback of the reactions change.
///
/// @param reactions Message reaction change info list
/// @param changeInfoList Message reaction change info list
@interface ZIMMessageReactionsChangedEventResult : NSObject

/// Message reaction change info list
@property (nonatomic, strong) NSArray<ZIMMessageReaction *> *reactions;

/// Message reaction change info list
@property (nonatomic, strong) NSArray<ZIMMessageReactionChangeInfo *> *changeInfoList;

@end

/// Triggered when messages are received.
///
/// @param messageList message list
/// @param receivedInfo Message received info
@interface ZIMMessageReceivedEventResult : NSObject

/// message list
@property (nonatomic, strong) NSArray<ZIMMessage *> *messageList;

/// Message received info
@property (nonatomic, strong) ZIMMessageReceivedInfo *receivedInfo;

@end

/// Triggered when the community list changes.
///
/// @param changeInfoList List of community change information.
@interface ZIMCommunityListChangedEventResult : NSObject

/// List of community change information.
@property (nonatomic, strong) NSArray<ZIMCommunityChangeInfo *> *changeInfoList;

@end

/// Triggered when the self community application list changes.
///
/// @param changeInfoList List of community application change information.
@interface ZIMCommunitySelfApplicationListChangedEventResult : NSObject

/// List of community application change information.
@property (nonatomic, strong) NSArray<ZIMCommunityApplicationChangeInfo *> *changeInfoList;

@end

/// Triggered when the community application review list changes.
///
/// @param communityID Community ID.
/// @param changeInfoList List of community application change information.
@interface ZIMCommunityApplicationListChangedEventResult : NSObject

/// Community ID.
@property (nonatomic, copy) NSString *communityID;

/// List of community application change information.
@property (nonatomic, strong) NSArray<ZIMCommunityApplicationChangeInfo *> *changeInfoList;

@end

/// Triggered when community information is updated.
///
/// @param updateInfoList List of community information updates.
@interface ZIMCommunityInfoUpdatedEventResult : NSObject

/// List of community information updates.
@property (nonatomic, strong) NSArray<ZIMCommunityFullInfoUpdateInfo *> *updateInfoList;

@end

/// Triggered when a community member's state changes.
///
/// @param communityID Community ID.
/// @param changeInfoList List of community member state changes.
@interface ZIMCommunityMemberStateChangedEventResult : NSObject

/// Community ID.
@property (nonatomic, copy) NSString *communityID;

/// List of community member state changes.
@property (nonatomic, strong) NSArray<ZIMCommunityMemberStateChangeInfo *> *changeInfoList;

@end

/// Triggered when community member information is updated.
///
/// @param communityID Community ID.
/// @param updateInfoList List of community member information updates.
@interface ZIMCommunityMemberInfoUpdatedEventResult : NSObject

/// Community ID.
@property (nonatomic, copy) NSString *communityID;

/// List of community member information updates.
@property (nonatomic, strong) NSArray<ZIMCommunityMemberInfoUpdateInfo *> *updateInfoList;

@end

/// Triggered when the community channel list changes.
///
/// @param communityID Community ID.
/// @param changeInfoList List of community channel changes.
@interface ZIMCommunityChannelListChangedEventResult : NSObject

/// Community ID.
@property (nonatomic, copy) NSString *communityID;

/// List of community channel changes.
@property (nonatomic, strong) NSArray<ZIMCommunityChannelChangeInfo *> *changeInfoList;

@end

/// Triggered when community channel information is updated.
///
/// @param communityID Community ID.
/// @param updateInfoList List of community channel information updates.
@interface ZIMCommunityChannelInfoUpdatedEventResult : NSObject

/// Community ID.
@property (nonatomic, copy) NSString *communityID;

/// List of community channel information updates.
@property (nonatomic, strong) NSArray<ZIMCommunityChannelFullInfoUpdateInfo *> *updateInfoList;

@end

/// Callback of the log upload result.
///
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMLogUploadedCallback)(ZIMError *errorInfo);

/// Callback of the login result.
///
/// Available since: 1.2.0 and above.
/// Description: After the developer login, execute the callback of the result.
/// Use cases: Developers can use the [errorCode] in the callback to determine whether the login is successful.
/// Triggered when: When the developer calls the [loginWithUserID:config:callback:] interface, the callback will be triggered.
///
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMLoggedInCallback)(ZIMError *errorInfo);

/// Callback of the result of renewing the token.
///
/// @param token The renewed token.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMTokenRenewedCallback)(NSString *token, ZIMError *errorInfo);

/// The result of called the experimental API.
///
/// @param result The result returned by calling the experimental API in JSON string format. For details, please consult ZEGO technical support.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMExperimentalAPICalledCallback)(NSString *result, ZIMError *errorInfo);

/// Update the user name callback.
///
/// @param userName The updated user name.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMUserNameUpdatedCallback)(NSString *userName, ZIMError *errorInfo);

/// Callback for updating the user avatar URL.
///
/// @param userAvatarUrl The updated user avatar URL.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMUserAvatarUrlUpdatedCallback)(NSString *userAvatarUrl, ZIMError *errorInfo);

/// Update the user extended data callback.
///
/// @param extendedData The updated user extended data.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMUserExtendedDataUpdatedCallback)(NSString *extendedData, ZIMError *errorInfo);

/// The callback of the custom status update.
///
/// @param customStatus The updated user custom status.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMUserCustomStatusUpdatedCallback)(NSString *customStatus, ZIMError *errorInfo);

/// Update the user badge callback.
///
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMUserBadgeUpdatedCallback)(ZIMError *errorInfo);

/// Query the userInfo callback.
///
/// @param userList The queried user information list.
/// @param errorUserList The list of user IDs that failed to be queried.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMUsersInfoQueriedCallback)(NSArray<ZIMUserFullInfo *> *userList,
                                            NSArray<ZIMErrorUserInfo *> *errorUserList,
                                            ZIMError *errorInfo);

/// Update the result callback of the user offline push rule.
///
/// @param offlinePushRule The updated user offline push rule.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMUserOfflinePushRuleUpdatedCallback)(ZIMUserOfflinePushRule *offlinePushRule,
                                                      ZIMError *errorInfo);

/// Callback result of querying personal user information and rules.
///
/// @param selfUserInfo The current user information and rules.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMSelfUserInfoQueriedCallback)(ZIMSelfUserInfo *selfUserInfo, ZIMError *errorInfo);

/// Result callback of the queryUsersStatus interface for batch querying user online status.
///
/// @param userStatusList The queried user status list.
/// @param errorUserList The list of user IDs that failed to be queried.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMUsersStatusQueriedCallback)(NSArray<ZIMUserStatus *> *userStatusList,
                                              NSArray<ZIMErrorUserInfo *> *errorUserList,
                                              ZIMError *errorInfo);

/// Callback for the operation results of the batch subscription interface.
///
/// @param errorUserList The list of user IDs that failed to subscribe.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMUsersStatusSubscribedCallback)(NSArray<ZIMErrorUserInfo *> *errorUserList,
                                                 ZIMError *errorInfo);

/// Callback for canceling the operations of subscribing interfaces in a batch.
///
/// @param errorUserList The list of user IDs that failed to unsubscribe.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMUsersStatusUnsubscribedCallback)(NSArray<ZIMErrorUserInfo *> *errorUserList,
                                                   ZIMError *errorInfo);

/// Query for the current user subscription list operation results callback.
///
/// @param userStatusSubscriptionList The user status subscription list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMSubscribedUserStatusListQueriedCallback)(
    NSArray<ZIMUserStatusSubscription *> *userStatusSubscriptionList, ZIMError *errorInfo);

/// Conversation query callback.
///
/// @param conversation The queried conversation object.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationQueriedCallback)(ZIMConversation *conversation, ZIMError *errorInfo);

/// Callback for querying the specified conversations in batches.
///
/// @param conversations The list of conversations queried successfully.
/// @param errorConversationInfos The list of conversation base info that failed to be queried.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationsQueriedCallback)(
    NSArray<ZIMConversation *> *conversations,
    NSArray<ZIMConversationBaseInfo *> *errorConversationInfos, ZIMError *errorInfo);

/// Session list query callback.
///
/// @param conversationList The queried conversation list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationListQueriedCallback)(NSArray<ZIMConversation *> *conversationList,
                                                   ZIMError *errorInfo);

/// Query conversation unread total count callback.
///
/// @param unreadMessageCount The total count of unread messages across all conversations.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationTotalUnreadMessageCountQueriedCallback)(
    unsigned int unreadMessageCount, ZIMError *errorInfo);

/// Callback for conversation deletion.
///
/// @param conversationID The ID of the deleted conversation.
/// @param conversationType The type of the deleted conversation.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationDeletedCallback)(NSString *conversationID,
                                               ZIMConversationType conversationType,
                                               ZIMError *errorInfo);

/// Callback for conversations deletion.
///
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationsAllDeletedCallback)(ZIMError *errorInfo);

/// Callback for session unread clearing.
///
/// @param conversationID The conversation ID whose unread message count was cleared.
/// @param conversationType The conversation type whose unread message count was cleared.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationUnreadMessageCountClearedCallback)(
    NSString *conversationID, ZIMConversationType conversationType, ZIMError *errorInfo);

/// Callback for sessions unread clearing.
///
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationTotalUnreadMessageCountClearedCallback)(ZIMError *errorInfo);

/// Callback for conversation notification state settings.
///
/// @param conversationID The conversation ID for which the notification status was set.
/// @param conversationType The conversation type for which the notification status was set.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationNotificationStatusSetCallback)(NSString *conversationID,
                                                             ZIMConversationType conversationType,
                                                             ZIMError *errorInfo);

/// Callback interface for setting the read receipt conversation.
///
/// @param conversationID The conversation ID for which the receipt was sent.
/// @param conversationType The conversation type for which the receipt was sent.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationMessageReceiptReadSentCallback)(NSString *conversationID,
                                                              ZIMConversationType conversationType,
                                                              ZIMError *errorInfo);

/// Callback for conversation pinned state updated.
///
/// @param conversationID The conversation ID whose pinned state was updated.
/// @param conversationType The conversation type whose pinned state was updated.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationPinnedStateUpdatedCallback)(NSString *conversationID,
                                                          ZIMConversationType conversationType,
                                                          ZIMError *errorInfo);

/// Callback for querying the pinned conversation list.
///
/// @param conversationList The queried pinned conversation list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationPinnedListQueriedCallback)(
    NSArray<ZIMConversation *> *conversationList, ZIMError *errorInfo);

/// Sets the callback for the session draft.
///
/// @param conversationID The conversation ID for which the draft was set.
/// @param conversationType The conversation type for which the draft was set.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationDraftSetCallback)(NSString *conversationID,
                                                ZIMConversationType conversationType,
                                                ZIMError *errorInfo);

/// Callback for conversation mark set.
///
/// @param failedConversationInfos The list of conversation info objects that failed to have marks set.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationMarkSetCallback)(
    NSArray<ZIMConversationBaseInfo *> *failedConversationInfos, ZIMError *errorInfo);

/// Callback for conversation extra data set.
///
/// @param failedConversationInfos The list of conversation info objects that failed to have extra data set.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationExtendedDataSetCallback)(
    NSArray<ZIMConversationBaseInfo *> *failedConversationInfos, ZIMError *errorInfo);

/// Callback for the result of setting the message self-destruction duration in a conversation.
///
/// @param conversationID The ID of the conversation for which the setting was applied.
/// @param conversationType The type of the conversation for which the setting was applied.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationMessageDestructDurationSetCallback)(
    NSString *conversationID, ZIMConversationType conversationType, ZIMError *errorInfo);

/// Search for the return of local conversations results based on local messages.
///
/// @param conversationSearchInfoList The list of searched conversation results.
/// @param nextFlag Anchor for the next page query.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationsSearchedCallback)(
    NSArray<ZIMConversationSearchInfo *> *conversationSearchInfoList, unsigned int nextFlag,
    ZIMError *errorInfo);

/// Callback of the result of sending the message.
///
/// @param message Message object.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageSentCallback)(ZIMMessage *message, ZIMError *errorInfo);

/// The developer uses this callback to get a list of queried messages, which can be used to display historical messages.
///
/// @param conversationID Conversation ID.
/// @param conversationType Conversation type.
/// @param messageList Message list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageQueriedCallback)(NSString *conversationID,
                                          ZIMConversationType conversationType,
                                          NSArray<ZIMMessage *> *messageList, ZIMError *errorInfo);

/// A callback to delete a message.
///
/// @param conversationID Conversation ID.
/// @param conversationType Conversation type.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageDeletedCallback)(NSString *conversationID,
                                          ZIMConversationType conversationType,
                                          ZIMError *errorInfo);

/// Deletes callbacks of all messages for all sessions.
///
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMConversationMessagesAllDeletedCallback)(ZIMError *errorInfo);

/// Retracted news consequential reconciliation.
///
/// @param message Message object.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageRevokedCallback)(ZIMMessage *message, ZIMError *errorInfo);

/// Callback of the result of inserting the message.
///
/// @param message Message object.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageInsertedCallback)(ZIMMessage *message, ZIMError *errorInfo);

/// Callback for updating message local extension fields.
///
/// @param message Message object.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageLocalExtendedDataUpdatedCallback)(ZIMMessage *message,
                                                           ZIMError *errorInfo);

/// Callback interface for setting the read receipt message.
///
/// @param conversationID Conversation ID.
/// @param conversationType Conversation type.
/// @param errorMessageIDs Error message ID list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageReceiptsReadSentCallback)(NSString *conversationID,
                                                   ZIMConversationType conversationType,
                                                   NSArray<NSNumber *> *errorMessageIDs,
                                                   ZIMError *errorInfo);

/// Callback interface for query receipt message read.
///
/// @param infos Message receipt information list.
/// @param errorMessageIDs Error message ID list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageReceiptsInfoQueriedCallback)(NSArray<ZIMMessageReceiptInfo *> *infos,
                                                      NSArray<NSString *> *errorMessageIDs,
                                                      ZIMError *errorInfo);

/// The result callback of the download completion of the media message.
///
/// @param message Message object.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMediaDownloadedCallback)(ZIMMessage *message, ZIMError *errorInfo);

/// Progress callback for downloading media messages.
///
/// @param message Message object.
/// @param currentFileSize Current file size.
/// @param totalFileSize Total file size.
typedef void (^ZIMMediaDownloadingProgress)(ZIMMessage *message, unsigned long long currentFileSize,
                                            unsigned long long totalFileSize);

/// Return of local message search results.
///
/// @param conversationID Conversation ID.
/// @param conversationType Conversation type.
/// @param messageList Message list.
/// @param nextMessage Next message object.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessagesSearchedCallback)(NSString *conversationID,
                                            ZIMConversationType conversationType,
                                            NSArray<ZIMMessage *> *messageList,
                                            ZIMMessage *_Nullable nextMessage, ZIMError *errorInfo);

/// Return of local message search results.
///
/// @param messageList Message list.
/// @param nextMessage Next message object.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessagesGlobalSearchedCallback)(NSArray<ZIMMessage *> *messageList,
                                                  ZIMMessage *_Nullable nextMessage,
                                                  ZIMError *errorInfo);

/// The addition of return for message reactions.
///
/// @param reaction Message reaction object.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageReactionAddedCallback)(ZIMMessageReaction *reaction, ZIMError *errorInfo);

/// The delete of return for message reactions.
///
/// @param reaction Message reaction object.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageReactionDeletedCallback)(ZIMMessageReaction *reaction,
                                                  ZIMError *errorInfo);

/// The delete of return for message reactions.
///
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageReactionsAllDeletedCallback)(ZIMError *errorInfo);

/// The return of the query for the details of the reaction.
///
/// @param message Message object.
/// @param userInfoList List of user reaction information.
/// @param reactionType Message reaction type.
/// @param nextFlag List query anchor, used to query the next page. The current value returns 0, which means that the list has been pulled out.
/// @param totalCount Total user count.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageReactionUserListQueriedCallback)(
    ZIMMessage *message, NSArray<ZIMMessageReactionUserFullInfo *> *userInfoList,
    NSString *reactionType, long long nextFlag, unsigned int totalCount, ZIMError *errorInfo);

/// Result callback for querying merge message details.
///
/// @param message Combine message object. The messageList in this object already contains the sub-message list of the merged message.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCombineMessageDetailQueriedCallback)(ZIMCombineMessage *message,
                                                       ZIMError *errorInfo);

/// The callback for querying the reply message list result.
///
/// @param messageList Message list.
/// @param nextFlag List query anchor, used to query the next page. The current value returns 0, which means that the list has been pulled out.
/// @param rootRepliedInfo Root message reply information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageRepliedListQueriedCallback)(NSArray<ZIMMessage *> *messageList,
                                                     long long nextFlag,
                                                     ZIMMessageRootRepliedInfo *rootRepliedInfo,
                                                     ZIMError *errorInfo);

/// Callback of the result of editing the message.
///
/// @param message Message object.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessageEditedCallback)(ZIMMessage *message, ZIMError *errorInfo);

/// Callback of the result of cancel sending the message.
///
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMSendingMessageCancelledCallback)(ZIMError *errorInfo);

/// Callback of the result of the message to be pinned or unpinned.
///
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMMessagePinnedCallback)(ZIMError *errorInfo);

/// The developer uses this callback to get a list of queried pinned messages, which can be used to display pinned messages.
///
/// @param messageList Message list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMPinnedMessageListQueriedCallback)(NSArray<ZIMMessage *> *messageList,
                                                    ZIMError *errorInfo);

/// Progress callback of the exported message.
///
/// @param exportedMessageCount The number of exported messages.
/// @param totalMessageCount The total number of messages.
typedef void (^ZIMMessageExportingProgress)(unsigned long long exportedMessageCount,
                                            unsigned long long totalMessageCount);

/// Callback for querying the results of the local cache.
///
/// @param fileCacheInfo File cache information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFileCacheQueriedCallback)(ZIMFileCacheInfo *fileCacheInfo, ZIMError *errorInfo);

/// Clears the callback of the local cache result.
///
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFileCacheClearedCallback)(ZIMError *errorInfo);

/// Callback of the result of creating the room.
///
/// @param roomInfo Room information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomCreatedCallback)(ZIMRoomFullInfo *roomInfo, ZIMError *errorInfo);

/// Callback of the result of joining the room.
///
/// @param roomInfo Room information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomJoinedCallback)(ZIMRoomFullInfo *roomInfo, ZIMError *errorInfo);

/// Callback of the result of entering the room.
///
/// @param roomInfo Room information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomEnteredCallback)(ZIMRoomFullInfo *roomInfo, ZIMError *errorInfo);

/// Callback of the result of switched rooms.
///
/// @param roomInfo Room information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomSwitchedCallback)(ZIMRoomFullInfo *roomInfo, ZIMError *errorInfo);

/// Callback of the result of leaving the room.
///
/// @param roomID Room ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomLeftCallback)(NSString *roomID, ZIMError *errorInfo);

/// Callback for the results of leaving all rooms.
///
/// @param roomIDs Room ID list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomAllLeftCallback)(NSArray<NSString *> *roomIDs, ZIMError *errorInfo);

/// Callback of the result of querying the room members list.
///
/// @param roomID Room ID.
/// @param memberList Room member list.
/// @param nextFlag Used to query the next page. The current value returns an empty string, which means that the list has been pulled out.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomMemberQueriedCallback)(NSString *roomID, NSArray<ZIMUserInfo *> *memberList,
                                             NSString *nextFlag, ZIMError *errorInfo);

/// Callback for the result of querying the specified member of the room.
///
/// @param roomID Room ID.
/// @param memberList Room member list.
/// @param errorUserList Error member list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomMembersQueriedCallback)(NSString *roomID,
                                              NSArray<ZIMRoomMemberInfo *> *memberList,
                                              NSArray<ZIMErrorUserInfo *> *errorUserList,
                                              ZIMError *errorInfo);

/// Callback of the result of querying the online members count in the room.
///
/// @param roomID Room ID.
/// @param count Online member count.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomOnlineMemberCountQueriedCallback)(NSString *roomID, unsigned int count,
                                                        ZIMError *errorInfo);

/// The return of the operation result of the room attribute.
///
/// @param roomID Room ID.
/// @param errorKeys Error key list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomAttributesOperatedCallback)(NSString *roomID, NSArray<NSString *> *errorKeys,
                                                  ZIMError *errorInfo);

/// The return of the result of the room attribute combination operation.
///
/// @param roomID Room ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomAttributesBatchOperatedCallback)(NSString *roomID, ZIMError *errorInfo);

/// Return of room attribute query results.
///
/// @param roomID Room ID.
/// @param roomAttributes Room attributes.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomAttributesQueriedCallback)(
    NSString *roomID, NSDictionary<NSString *, NSString *> *roomAttributes, ZIMError *errorInfo);

/// Callback of the result of setting room member attributes.
///
/// @param roomID Room ID.
/// @param infos Room member attribute operation information list.
/// @param errorUserList Error member list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomMembersAttributesOperatedCallback)(
    NSString *roomID, NSArray<ZIMRoomMemberAttributesOperatedInfo *> *infos,
    NSArray<NSString *> *errorUserList, ZIMError *errorInfo);

/// Returns the results of batch query of room user attributes.
///
/// @param roomID Room ID.
/// @param infos Room member attribute information list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomMembersAttributesQueriedCallback)(
    NSString *roomID, NSArray<ZIMRoomMemberAttributesInfo *> *infos, ZIMError *errorInfo);

/// Returns the query result of the user attribute list in the room.
///
/// @param roomID Room ID.
/// @param infos Room member attribute information list.
/// @param nextFlag Used to query the next page. The current value returns 0, which means that the list has been pulled out.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMRoomMemberAttributesListQueriedCallback)(
    NSString *roomID, NSArray<ZIMRoomMemberAttributesInfo *> *infos, NSString *nextFlag,
    ZIMError *errorInfo);

/// Returns the result of creating a group.
///
/// @param groupInfo Group information.
/// @param userList Group member information list.
/// @param errorUserList Error member list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupCreatedCallback)(ZIMGroupFullInfo *groupInfo,
                                        NSArray<ZIMGroupMemberInfo *> *userList,
                                        NSArray<ZIMErrorUserInfo *> *errorUserList,
                                        ZIMError *errorInfo);

/// Returns the result of dismissing the group.
///
/// @param groupID Group ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupDismissedCallback)(NSString *groupID, ZIMError *errorInfo);

/// Returns the result of joining the group.
///
/// @param groupInfo Group information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupJoinedCallback)(ZIMGroupFullInfo *groupInfo, ZIMError *errorInfo);

/// Return of the result of leaving the group.
///
/// @param groupID Group ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupLeftCallback)(NSString *groupID, ZIMError *errorInfo);

/// The result of the user being invited to the group is returned.
///
/// @param groupID Group ID.
/// @param userList Group member information list.
/// @param errorUserList Error member list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupUsersInvitedCallback)(NSString *groupID,
                                             NSArray<ZIMGroupMemberInfo *> *userList,
                                             NSArray<ZIMErrorUserInfo *> *errorUserList,
                                             ZIMError *errorInfo);

/// Returns the result of kicking out a group member.
///
/// @param groupID Group ID.
/// @param kickedUserIDList List of user IDs kicked out.
/// @param errorUserList Error member list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupMemberKickedCallback)(NSString *groupID,
                                             NSArray<NSString *> *kickedUserIDList,
                                             NSArray<ZIMErrorUserInfo *> *errorUserList,
                                             ZIMError *errorInfo);

/// Returns the result of the group owner assignment.
///
/// @param groupID Group ID.
/// @param toUserID New group owner user ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupOwnerTransferredCallback)(NSString *groupID, NSString *toUserID,
                                                 ZIMError *errorInfo);

/// Returns the result of the group name update.
///
/// @param groupID Group ID.
/// @param groupName Group name.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupNameUpdatedCallback)(NSString *groupID, NSString *groupName,
                                            ZIMError *errorInfo);

/// Returns the result of the group avatar URL update.
///
/// @param groupID Group ID.
/// @param groupAvatarUrl Group avatar URL.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupAvatarUrlUpdatedCallback)(NSString *groupID, NSString *groupAvatarUrl,
                                                 ZIMError *errorInfo);

/// The return of the results of the group announcement update.
///
/// @param groupID Group ID.
/// @param groupNotice Group notice.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupNoticeUpdatedCallback)(NSString *groupID, NSString *groupNotice,
                                              ZIMError *errorInfo);

/// Returns the result of the group alias update.
///
/// @param groupID Group ID.
/// @param groupAlias Group alias.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupAliasUpdatedCallback)(NSString *groupID, NSString *groupAlias,
                                             ZIMError *errorInfo);

/// Returns the result of querying group information.
///
/// @param groupInfo Group information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupInfoQueriedCallback)(ZIMGroupFullInfo *groupInfo, ZIMError *errorInfo);

/// Returns the result of a group attribute operation.
///
/// @param groupID Group ID.
/// @param errorKeys Error keys.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupAttributesOperatedCallback)(NSString *groupID,
                                                   NSArray<NSString *> *errorKeys,
                                                   ZIMError *errorInfo);

/// The return of query group attribute results.
///
/// @param groupID Group ID.
/// @param groupAttributes Group attributes.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupAttributesQueriedCallback)(
    NSString *groupID, NSDictionary<NSString *, NSString *> *groupAttributes, ZIMError *errorInfo);

/// Returns the result of the member role update.
///
/// @param groupID Group ID.
/// @param forUserID User ID.
/// @param role User role.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupMemberRoleUpdatedCallback)(NSString *groupID, NSString *forUserID,
                                                  ZIMGroupMemberRole role, ZIMError *errorInfo);

/// Returns the result of the group member's nickname update.
///
/// @param groupID Group ID.
/// @param forUserID User ID.
/// @param nickname User nickname.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupMemberNicknameUpdatedCallback)(NSString *groupID, NSString *forUserID,
                                                      NSString *nickname, ZIMError *errorInfo);

/// Returns the result of the group member query.
///
/// @param groupID Group ID.
/// @param userInfo Group member user information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupMemberInfoQueriedCallback)(NSString *groupID, ZIMGroupMemberInfo *userInfo,
                                                  ZIMError *errorInfo);

/// Returns the results of the query group list.
///
/// @param groupList Group list.
/// @param nextFlag The pagination anchor returned by the SDK is 0 if it means the list has been completely queried, and non-0 if it means there is still data to be queried.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupListQueriedCallback)(NSArray<ZIMGroup *> *groupList, long long nextFlag,
                                            ZIMError *errorInfo);

/// Returns the result of querying the group member list.
///
/// @param groupID Group ID.
/// @param userList Group member list.
/// @param nextFlag Used to query the next page. The current value returns 0, which means that the list has been pulled out.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupMemberListQueriedCallback)(NSString *groupID,
                                                  NSArray<ZIMGroupMemberInfo *> *userList,
                                                  unsigned int nextFlag, ZIMError *errorInfo);

/// Returns the result of querying the group member count.
///
/// @param groupID Group ID.
/// @param count Group member count.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupMemberCountQueriedCallback)(NSString *groupID, unsigned int count,
                                                   ZIMError *errorInfo);

/// Callback interface for querying the specific read/unread member list of group receipt messages.
///
/// @param groupID Group ID.
/// @param userList Group member list.
/// @param nextFlag Used to query the next page. The current value returns 0, which means that the list has been pulled out.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupMessageReceiptMemberListQueriedCallback)(
    NSString *groupID, NSArray<ZIMGroupMemberInfo *> *userList, unsigned int nextFlag,
    ZIMError *errorInfo);

/// Returns the result of the group mute info update.
///
/// @param groupID Group ID.
/// @param isMute Whether to mute.
/// @param mutedInfo Group mute information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupMutedCallback)(NSString *groupID, BOOL isMute, ZIMGroupMuteInfo *mutedInfo,
                                      ZIMError *errorInfo);

/// Returns the result of the group members mute info update.
///
/// @param groupID Group ID.
/// @param isMute Whether to mute.
/// @param duration Mute duration.
/// @param mutedUserIDs List of muted member userIDs.
/// @param errorUserList List of user information that failed to be muted.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupMembersMutedCallback)(NSString *groupID, BOOL isMute, int duration,
                                             NSArray<NSString *> *mutedUserIDs,
                                             NSArray<ZIMErrorUserInfo *> *errorUserList,
                                             ZIMError *errorInfo);

/// Returns the result of querying the group muted member list.
///
/// @param groupID Group ID.
/// @param nextFlag Used to query the next page. The current value returns 0, which means that the list has been pulled out.
/// @param userList Group member list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupMemberMutedListQueriedCallback)(NSString *groupID,
                                                       unsigned long long nextFlag,
                                                       NSArray<ZIMGroupMemberInfo *> *userList,
                                                       ZIMError *errorInfo);

/// Returns the result of search a group.
///
/// @param groupSearchInfoList Group search information list.
/// @param nextFlag Used to query the next page. The current value returns 0, which means that the list has been pulled out.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupsSearchedCallback)(NSArray<ZIMGroupSearchInfo *> *groupSearchInfoList,
                                          unsigned int nextFlag, ZIMError *errorInfo);

/// Returns the result of search a group members.
///
/// @param groupID Group ID.
/// @param userList Group member list.
/// @param nextFlag Used to query the next page. The current value returns 0, which means that the list has been pulled out.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupMembersSearchedCallback)(NSString *groupID,
                                                NSArray<ZIMGroupMemberInfo *> *userList,
                                                unsigned int nextFlag, ZIMError *errorInfo);

/// The return of the results of the group verification mode update.
///
/// @param groupID Group ID.
/// @param mode Group join mode.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupJoinModeUpdatedCallback)(NSString *groupID, ZIMGroupJoinMode mode,
                                                ZIMError *errorInfo);

/// The return of the results of the group verification mode update.
///
/// @param groupID Group ID.
/// @param mode Group invite mode.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupInviteModeUpdatedCallback)(NSString *groupID, ZIMGroupInviteMode mode,
                                                  ZIMError *errorInfo);

/// The return of the results of the group verification mode update.
///
/// @param groupID Group ID.
/// @param mode Group be invite mode.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupBeInviteModeUpdatedCallback)(NSString *groupID, ZIMGroupBeInviteMode mode,
                                                    ZIMError *errorInfo);

/// The return of the results of the group join application sent.
///
/// @param groupID Group ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupJoinApplicationSentCallback)(NSString *groupID, ZIMError *errorInfo);

/// The return of the results of the group join application accept.
///
/// @param groupID Group ID.
/// @param userID User ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupJoinApplicationAcceptedCallback)(NSString *groupID, NSString *userID,
                                                        ZIMError *errorInfo);

/// The return of the results of the group join application reject.
///
/// @param groupID Group ID.
/// @param userID User ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupJoinApplicationRejectedCallback)(NSString *groupID, NSString *userID,
                                                        ZIMError *errorInfo);

/// The return of the results of the group invite application sent.
///
/// @param groupID Group ID.
/// @param errorUserList Invite failed user information list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupInviteApplicationsSentCallback)(NSString *groupID,
                                                       NSArray<ZIMErrorUserInfo *> *errorUserList,
                                                       ZIMError *errorInfo);

/// The return of the results of the group invite application accept.
///
/// @param groupInfo Group information.
/// @param inviterUserID Inviter user ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupInviteApplicationAcceptedCallback)(ZIMGroupFullInfo *groupInfo,
                                                          NSString *inviterUserID,
                                                          ZIMError *errorInfo);

/// The return of the results of the group invite application accept.
///
/// @param groupID Group information.
/// @param inviterUserID Inviter user ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupInviteApplicationRejectedCallback)(NSString *groupID,
                                                          NSString *inviterUserID,
                                                          ZIMError *errorInfo);

/// Query the callback of group application list.
///
/// @param applicationList Group application information list.
/// @param nextFlag Pagination flag, used to get the next page. The current value returns 0, indicating that all data has been pulled out.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMGroupApplicationListQueriedCallback)(
    NSArray<ZIMGroupApplicationInfo *> *applicationList, unsigned long long nextFlag,
    ZIMError *errorInfo);

/// Callback for the result of querying the self group application list.
///
/// @param applicationList Group application information list.
/// @param nextFlag Pagination flag, used to get the next page. The current value returns 0, indicating that all data has been pulled out.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website to find solutions.
typedef void (^ZIMGroupSelfApplicationListQueriedCallback)(
    NSArray<ZIMGroupApplicationInfo *> *applicationList, unsigned long long nextFlag,
    ZIMError *errorInfo);

/// Action callback for sending a call invitation.
///
/// @param callID Call ID.
/// @param info Call invitation information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCallInvitationSentCallback)(NSString *callID, ZIMCallInvitationSentInfo *info,
                                              ZIMError *errorInfo);

/// Callback result of inviting the current call.
///
/// @param callID Call ID.
/// @param info Calling invitation information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCallingInvitationSentCallback)(NSString *callID,
                                                 ZIMCallingInvitationSentInfo *info,
                                                 ZIMError *errorInfo);

/// Callback for the action to cancel the call invitation.
///
/// @param callID Call ID.
/// @param errorInvitees Call invitation failed user ID list.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCallCancelSentCallback)(NSString *callID, NSArray<NSString *> *errorInvitees,
                                          ZIMError *errorInfo);

/// Action callback for accepting call invitations.
///
/// @param callID Call ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCallAcceptanceSentCallback)(NSString *callID, ZIMError *errorInfo);

/// Action callback for rejecting a call invitation.
///
/// @param callID Call ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCallRejectionSentCallback)(NSString *callID, ZIMError *errorInfo);

/// Result callback of joining the call invitation.
///
/// @param callID Call ID.
/// @param info Call join information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCallJoinSentCallback)(NSString *callID, ZIMCallJoinSentInfo *info,
                                        ZIMError *errorInfo);

/// Quit the callback closure of the call invitation operation.
///
/// @param callID Call ID.
/// @param info Call quit information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCallQuitSentCallback)(NSString *callID, ZIMCallQuitSentInfo *info,
                                        ZIMError *errorInfo);

/// Result callback of ending the call invitation.
///
/// @param callID Call ID.
/// @param info Call end information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCallEndSentCallback)(NSString *callID, ZIMCallEndedSentInfo *info,
                                       ZIMError *errorInfo);

/// Result Callback of querying the call list.
///
/// @param callList Call information list.
/// @param nextFlag Pagination flag, used to get the next page. The current value returns 0, indicating that all data has been pulled out.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCallInvitationListQueriedCallback)(NSArray<ZIMCallInfo *> *callList,
                                                     long long nextFlag, ZIMError *errorInfo);

/// Add a friend result callback.
///
/// @param friendInfo Friend information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFriendAddedCallback)(ZIMFriendInfo *friendInfo, ZIMError *errorInfo);

/// Return results of deleting friends.
///
/// @param errorUserList Friend information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFriendsDeletedCallback)(NSArray<ZIMErrorUserInfo *> *errorUserList,
                                          ZIMError *errorInfo);

/// The returned result of querying the friends list.
///
/// @param friendList Friend information list.
/// @param nextFlag Pagination flag, used to get the next page. The current value returns 0, indicating that all data has been pulled out.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFriendListQueriedCallback)(NSArray<ZIMFriendInfo *> *friendList,
                                             unsigned int nextFlag, ZIMError *errorInfo);

/// Return results of querying friend information in batches.
///
/// @param friendInfos Friend information list.
/// @param errorUserList Friend information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFriendsInfoQueriedCallback)(NSArray<ZIMFriendInfo *> *friendInfos,
                                              NSArray<ZIMErrorUserInfo *> *errorUserList,
                                              ZIMError *errorInfo);

/// Check the friend relationship result.
///
/// @param relationInfos Friend relationship information list.
/// @param errorUserList Friend information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFriendsRelationCheckedCallback)(NSArray<ZIMFriendRelationInfo *> *relationInfos,
                                                  NSArray<ZIMErrorUserInfo *> *errorUserList,
                                                  ZIMError *errorInfo);

/// The result of sending a friend application.
///
/// @param applicationInfo Friend application information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFriendApplicationSentCallback)(ZIMFriendApplicationInfo *applicationInfo,
                                                 ZIMError *errorInfo);

/// Accept the returned result of friend application.
///
/// @param friendInfo Friend information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFriendApplicationAcceptedCallback)(ZIMFriendInfo *friendInfo,
                                                     ZIMError *errorInfo);

/// Accept the returned result of friend application.
///
/// @param userInfo User information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFriendApplicationRejectedCallback)(ZIMUserInfo *userInfo, ZIMError *errorInfo);

/// The result of sending a friend application.
///
/// @param applicationList Friend application information list.
/// @param nextFlag Pagination flag, used to get the next page. The current value returns 0, indicating that all data has been pulled out.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFriendApplicationListQueriedCallback)(
    NSArray<ZIMFriendApplicationInfo *> *applicationList, unsigned int nextFlag,
    ZIMError *errorInfo);

/// Return results of updating friend alias.
///
/// @param friendInfo Friend information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFriendAliasUpdatedCallback)(ZIMFriendInfo *friendInfo, ZIMError *errorInfo);

/// Return results of updating friend attributes.
///
/// @param friendInfo Friend information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFriendAttributesUpdatedCallback)(ZIMFriendInfo *friendInfo, ZIMError *errorInfo);

/// Search results returned by local friends.
///
/// @param friendInfos Friend information list.
/// @param nextFlag Pagination flag, used to get the next page. The current value returns 0, indicating that all data has been pulled out.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMFriendsSearchedCallback)(NSArray<ZIMFriendInfo *> *friendInfos,
                                           unsigned int nextFlag, ZIMError *errorInfo);

/// Callback for operation results of adding users to the blacklist.
///
/// @param errorUserList User information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMBlacklistUsersAddedCallback)(NSArray<ZIMErrorUserInfo *> *errorUserList,
                                               ZIMError *errorInfo);

/// The callback result of the operation to remove the user from the blacklist.
///
/// @param errorUserList User information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMBlacklistUsersRemovedCallback)(NSArray<ZIMErrorUserInfo *> *errorUserList,
                                                 ZIMError *errorInfo);

/// Query the blacklist result callback.
///
/// @param blacklist Blacklist user information list.
/// @param nextFlag Pagination flag, used to get the next page. The current value returns 0, indicating that all data has been pulled out.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMBlacklistQueriedCallback)(NSArray<ZIMUserInfo *> *blacklist,
                                            unsigned int nextFlag, ZIMError *errorInfo);

/// Blacklist check result callback.
///
/// @param isUserInBlacklist Whether in blacklist.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMBlacklistCheckedCallback)(BOOL isUserInBlacklist, ZIMError *errorInfo);

/// Callback of the result of creating a community.
///
/// @param communityInfo Community information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityCreatedCallback)(ZIMCommunityFullInfo *communityInfo,
                                            ZIMError *errorInfo);

/// Callback of the result of dismissing a community.
///
/// @param communityID Community ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityDismissedCallback)(NSString *communityID, ZIMError *errorInfo);

/// Callback of the result of joining a community.
///
/// @param communityInfo Community information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityJoinedCallback)(ZIMCommunityFullInfo *communityInfo,
                                           ZIMError *errorInfo);

/// Callback of the result of leaving a community.
///
/// @param communityID Community ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityLeftCallback)(NSString *communityID, ZIMError *errorInfo);

/// Callback of the result of joining a community as a visitor.
///
/// @param communityInfo Community information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityAsVisitorEnteredCallback)(ZIMCommunityFullInfo *communityInfo,
                                                     ZIMError *errorInfo);

/// Callback of the result of leaving a community as a visitor.
///
/// @param communityID Community ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityAsVisitorQuitCallback)(NSString *communityID, ZIMError *errorInfo);

/// Callback of updating the message fetch count for community visitors.
///
/// @param communityID Community ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityVisitorFetchMessageCountUpdatedCallback)(NSString *communityID,
                                                                    ZIMError *errorInfo);

/// Callback of updating the message fetch time duration for community visitors.
///
/// @param communityID Community ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityVisitorFetchMessageDurationUpdatedCallback)(NSString *communityID,
                                                                       ZIMError *errorInfo);

/// Callback of the result of querying the community list.
///
/// @param communityList Community list.
/// @param nextFlag Next query community list flag.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityListQueriedCallback)(NSArray<ZIMCommunity *> *communityList,
                                                long long nextFlag, ZIMError *errorInfo);

/// Callback of the result of updating the community name.
///
/// @param communityID Community ID.
/// @param communityName Community name.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityNameUpdatedCallback)(NSString *communityID, NSString *communityName,
                                                ZIMError *errorInfo);

/// Callback of the result of updating the community avatar URL.
///
/// @param communityID Community ID.
/// @param communityAvatarUrl Community avatar URL.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityAvatarUrlUpdatedCallback)(NSString *communityID,
                                                     NSString *communityAvatarUrl,
                                                     ZIMError *errorInfo);

/// Callback of the result of updating the community notice.
///
/// @param communityID Community ID.
/// @param communityNotice Community notice.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityNoticeUpdatedCallback)(NSString *communityID, NSString *communityNotice,
                                                  ZIMError *errorInfo);

/// Callback of the result of updating the community join mode.
///
/// @param communityID Community ID.
/// @param joinMode The updated community join mode.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityJoinModeUpdatedCallback)(NSString *communityID,
                                                    ZIMCommunityJoinMode joinMode,
                                                    ZIMError *errorInfo);

/// The return of the results of the community join application sent.
///
/// @param communityID Community ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityJoinApplicationSentCallback)(NSString *communityID, ZIMError *errorInfo);

/// The return of the results of the community join application canceled.
///
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityJoinApplicationCancelledCallback)(ZIMError *errorInfo);

/// The return of the results of the community join application accepted.
///
/// @param communityID Community ID.
/// @param userID The ID of the user who submitted the application.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityJoinApplicationAcceptedCallback)(NSString *communityID, NSString *userID,
                                                            ZIMError *errorInfo);

/// The return of the results of the community join application rejected.
///
/// @param communityID Community ID.
/// @param userID The ID of the user who submitted the application.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityJoinApplicationRejectedCallback)(NSString *communityID, NSString *userID,
                                                            ZIMError *errorInfo);

/// Callback for the result of querying the community application list.
///
/// @param applicationList Community application list.
/// @param nextFlag The pagination flag for querying the next page, which uses the applyID as the anchor (the applyID of the last application in the current page). 0 means no more data; otherwise pass it to the config's nextFlag to query the next page.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityApplicationListQueriedCallback)(
    NSArray<ZIMCommunityApplicationInfo *> *applicationList, long long nextFlag,
    ZIMError *errorInfo);

/// Callback for the result of querying the self community application list.
///
/// @param applicationList Community application list.
/// @param nextFlag The pagination flag for querying the next page, which uses the applyID as the anchor (the applyID of the last application in the current page). 0 means no more data; otherwise pass it to the config's nextFlag to query the next page.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunitySelfApplicationListQueriedCallback)(
    NSArray<ZIMCommunityApplicationInfo *> *applicationList, long long nextFlag,
    ZIMError *errorInfo);

/// Callback of the result of operating community attributes.
///
/// @param communityID Community ID.
/// @param errorKeys Error keys.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityAttributesOperatedCallback)(NSString *communityID,
                                                       NSArray<NSString *> *errorKeys,
                                                       ZIMError *errorInfo);

/// Callback of the result of setting the community notification status.
///
/// @param communityID Community ID.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityNotificationStatusSetCallback)(NSString *communityID,
                                                          ZIMError *errorInfo);

/// Callback of the result of querying community information.
///
/// @param communityInfo Community information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityInfoQueriedCallback)(ZIMCommunityFullInfo *communityInfo,
                                                ZIMError *errorInfo);

/// Callback of the result of inviting users into the community.
///
/// @param communityID Community ID.
/// @param errorUserList The error userID list
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityUsersInvitedCallback)(NSString *communityID,
                                                 NSArray<ZIMErrorUserInfo *> *errorUserList,
                                                 ZIMError *errorInfo);

/// Callback of the result of kicking members from the community.
///
/// @param communityID Community ID.
/// @param errorUserList The error userID list
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityMembersKickedCallback)(NSString *communityID,
                                                  NSArray<ZIMErrorUserInfo *> *errorUserList,
                                                  ZIMError *errorInfo);

/// Callback of the result of updating a community member's role.
///
/// @param communityID Community ID.
/// @param forUserID The user ID of the target user.
/// @param memberRole member role value
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityMemberRoleUpdatedCallback)(NSString *communityID, NSString *forUserID,
                                                      ZIMCommunityMemberRole memberRole,
                                                      ZIMError *errorInfo);

/// Callback of the result of transferring the community owner.
///
/// @param communityID Community ID.
/// @param toUserID The user ID of the new community owner.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityOwnerTransferredCallback)(NSString *communityID, NSString *toUserID,
                                                     ZIMError *errorInfo);

/// Callback of the result of querying the community member list.
///
/// @param communityID Community ID.
/// @param memberList Community member list.
/// @param nextFlag Anchor for the next community member list query.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityMemberListQueriedCallback)(NSString *communityID,
                                                      NSArray<ZIMCommunityMemberInfo *> *memberList,
                                                      long long nextFlag, ZIMError *errorInfo);

/// Callback of the result of querying specific community members.
///
/// @param communityID Community ID.
/// @param memberList List of queried community members.
/// @param errorUserList List of users that failed to be queried.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityMembersQueriedCallback)(NSString *communityID,
                                                   NSArray<ZIMCommunityMemberInfo *> *memberList,
                                                   NSArray<ZIMErrorUserInfo *> *errorUserList,
                                                   ZIMError *errorInfo);

/// Callback of the result of creating a community channel.
///
/// @param channelInfo Community channel information.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityChannelCreatedCallback)(ZIMCommunityChannelFullInfo *channelInfo,
                                                   ZIMError *errorInfo);

/// Callback of the result of dismissing a community channel.
///
/// @param communityID Community ID.
/// @param channelID Community channel ID
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityChannelDismissedCallback)(NSString *communityID, NSString *channelID,
                                                     ZIMError *errorInfo);

/// Callback of the result of updating the community channel name.
///
/// @param communityID Community ID.
/// @param channelID Community channel ID
/// @param channelName Community channel name.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityChannelNameUpdatedCallback)(NSString *communityID, NSString *channelID,
                                                       NSString *channelName, ZIMError *errorInfo);

/// Callback of the result of updating the community channel avatar URL.
///
/// @param communityID Community ID.
/// @param channelID Community channel ID
/// @param channelAvatarUrl Community avatar URL.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityChannelAvatarUrlUpdatedCallback)(NSString *communityID,
                                                            NSString *channelID,
                                                            NSString *channelAvatarUrl,
                                                            ZIMError *errorInfo);

/// Callback of the result of updating the community channel notice.
///
/// @param communityID Community ID.
/// @param channelID Community channel ID
/// @param channelNotice Community channel notice.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityChannelNoticeUpdatedCallback)(NSString *communityID, NSString *channelID,
                                                         NSString *channelNotice,
                                                         ZIMError *errorInfo);

/// Callback of the result of operating community channel attributes.
///
/// @param communityID Community ID.
/// @param channelID Community channel ID.
/// @param errorKeys Error keys.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityChannelAttributesOperatedCallback)(NSString *communityID,
                                                              NSString *channelID,
                                                              NSArray<NSString *> *errorKeys,
                                                              ZIMError *errorInfo);

/// Callback of the result of querying community channel information.
///
/// @param communityID Community ID.
/// @param channelInfos List of queried community channels.
/// @param errorChannelIDs List of channel IDs that failed to be queried.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityChannelsInfoQueriedCallback)(
    NSString *communityID, NSArray<ZIMCommunityChannelFullInfo *> *channelInfos,
    NSArray<NSString *> *errorChannelIDs, ZIMError *errorInfo);

/// Callback of the result of querying the community channel list.
///
/// @param communityID Community ID.
/// @param channelList Community channel list.
/// @param nextFlag Anchor for the next channel list query.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityChannelListQueriedCallback)(NSString *communityID,
                                                       NSArray<ZIMCommunityChannel *> *channelList,
                                                       long long nextFlag, ZIMError *errorInfo);

/// Callback of the result of muting community members.
///
/// @param communityID Community ID.
/// @param channelID The channel ID. Empty means muted at the community level.
/// @param isMute Whether to mute the members.
/// @param errorUserList List of users that failed to be muted.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityMembersMutedCallback)(NSString *communityID, NSString *channelID,
                                                 BOOL isMute,
                                                 NSArray<ZIMErrorUserInfo *> *errorUserList,
                                                 ZIMError *errorInfo);

/// Callback of the result of muting community channels.
///
/// @param communityID Community ID.
/// @param isMute Whether to mute the channels.
/// @param errorChannelIDs List of channel IDs that failed to be muted.
/// @param errorInfo Error code information, used to obtain the result of the interface call. code is 0 for success, and non-0 for failure. When an interface call fails, developers should check the error code documentation on the official website for solutions.
typedef void (^ZIMCommunityChannelsMutedCallback)(NSString *communityID, BOOL isMute,
                                                  NSArray<NSString *> *errorChannelIDs,
                                                  ZIMError *errorInfo);

NS_ASSUME_NONNULL_END
