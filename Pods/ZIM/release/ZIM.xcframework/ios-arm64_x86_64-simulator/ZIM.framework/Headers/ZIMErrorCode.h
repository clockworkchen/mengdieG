

//
//  ZIMErrorCode.h
//  ZIM
//
//  Copyright © 2021 Zego. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The define of error code.
///
/// Description: Developers can find the details of the error code in the developer documentation website according to the error code.
///
/// Use cases: It can be used to collect and record errors in the process of using the SDK.
///
typedef NS_ENUM(NSUInteger, ZIMErrorCode) {

    /// Success without exception.
    ZIMErrorCodeSuccess = 0,

    /// Failed, the guarantee is wrong.
    ZIMErrorCodeFailed = 1,

    /// The incoming parameter is invalid. <br>Use case: Used to protect the bottom strategy when the interface call fails due to incorrect parameters.
    ZIMErrorCodeCommonModuleParamsInvalid = 6000001,

    /// The SDK is not initialized. <br>Use case: Used for error return when the ZIM SDK is not initialized successfully.
    ZIMErrorCodeCommonModuleEngineNotInit = 6000002,

    /// Invalid AppID. <br>Use case: Used for error return of failure due to invalid AppID.
    ZIMErrorCodeCommonModuleInvalidAppID = 6000003,

    /// Trigger SDK internal frequency limit.
    ZIMErrorCodeCommonModuleTriggerSDKFrequencyLimit = 6000004,

    /// Trigger background service frequency limit.
    ZIMErrorCodeCommonModuleTriggerServerFrequencyLimit = 6000005,

    /// The Switch server reported an error.
    ZIMErrorCodeCommonModuleSwitchServerError = 6000006,

    /// ZIM service internal error.
    ZIMErrorCodeCommonModuleIMServerError = 6000007,

    /// ZIM internal database error.
    ZIMErrorCodeCommonModuleIMDatabaseError = 6000008,

    /// Disconnected while sending request.
    ZIMErrorCodeCommonModuleIMServerDisconnect = 6000009,

    /// Failed to upload log.
    ZIMErrorCodeCommonModuleUploadLogError = 6000010,

    /// Illegal param.
    ZIMErrorCodeCommonModuleUserIsNotExist = 6000011,

    /// User background query frequency limit.
    ZIMErrorCodeCommonModuleUserInfoQueriedLimit = 6000012,

    /// User background query frequency limit. The current package does not support this operation.
    ZIMErrorCodeCommonModuleUnsupportedRequest = 6000013,

    /// The ZIM service is not activated. Please enable it on the ZEGO console first.
    ZIMErrorCodeCommonModuleUnactivatedIMServer = 6000014,

    /// The upper limit of daily active users of the AppID was exceeded. Procedure.
    ZIMErrorCodeCommonModuleExceedDAULimit = 6000015,

    /// The upper limit of the monthly active users of the AppID is exceeded. Procedure.
    ZIMErrorCodeCommonModuleExceedMAULimit = 6000016,

    /// Failed for blacklist limit.
    ZIMErrorCodeCommonModuleBlacklistLimit = 6000021,

    /// Login failed due to internal reasons.
    ZIMErrorCodeNetworkModuleCommonError = 6000101,

    /// Login failed due to internal reasons.
    ZIMErrorCodeNetworkModuleServerError = 6000102,

    /// Token is invalid.
    ZIMErrorCodeNetworkModuleTokenInvalid = 6000103,

    /// Network error.
    ZIMErrorCodeNetworkModuleNetworkError = 6000104,

    /// The request to the background timed out.
    ZIMErrorCodeNetworkModuleRequestTimeout = 6000105,

    /// Token expired.
    ZIMErrorCodeNetworkModuleTokenExpired = 6000106,

    /// Token version number is wrong.
    ZIMErrorCodeNetworkModuleTokenVersionError = 6000107,

    /// Token duration is too short.
    ZIMErrorCodeNetworkModuleTokenTimeIsTooShort = 6000108,

    /// rsp_proto_parse_error.
    ZIMErrorCodeNetworkModuleRspProtoParseError = 6000109,

    /// Logging in to multiple accounts on the current device.
    ZIMErrorCodeNetworkModuleUserHasAlreadyLogged = 6000111,

    /// User is not logged.
    ZIMErrorCodeNetworkModuleUserIsNotLogged = 6000121,

    /// The user has logged out.
    ZIMErrorCodeNetworkModuleUserHasAlreadyLoggedOut = 6000122,

    /// The user is offline. Procedure.
    ZIMErrorCodeNetworkModuleUserOffline = 6000123,

    /// The userID passed in for the offline login does not match the userID from the last successful login.
    ZIMErrorCodeNetworkModuleUserIDError = 6000124,

    /// Internal error sending message.
    ZIMErrorCodeMessageModuleCommonError = 6000201,

    /// Error sending message background service.
    ZIMErrorCodeMessageModuleServerError = 6000202,

    /// Message sending failed.
    ZIMErrorCodeMessageModuleSendMessageFailed = 6000203,

    /// The message target does not exist.
    ZIMErrorCodeMessageModuleTargetDoesNotExist = 6000204,

    /// The message edited failed.
    ZIMErrorCodeMessageModuleEditMessageFailed = 6000205,

    /// Message sending failed because the user actively canceled it.
    ZIMErrorCodeMessageModuleSendMessageFailedForCancelled = 6000206,

    /// Failed to cancel the message being sent.
    ZIMErrorCodeMessageModuleCancelSendingMessageFailed = 6000207,

    /// the message is not pinned.
    ZIMErrorCodeMessageModuleMessageIsNotPinned = 6000208,

    /// File generic error.
    ZIMErrorCodeMessageModuleFileError = 6000210,

    /// There are no errors in the file.
    ZIMErrorCodeMessageModuleFileNotExist = 6000211,

    /// File operation background error.
    ZIMErrorCodeMessageModuleFileServerError = 6000212,

    /// The file type is not supported. Procedure.
    ZIMErrorCodeMessageModuleFileTypeUnsupported = 6000213,

    /// The file size is invalid.
    ZIMErrorCodeMessageModuleFileSizeInvalid = 6000214,

    /// The duration of the audio and video files is invalid.
    ZIMErrorCodeMessageModuleFileDurationInvalid = 6000215,

    /// File permission error.
    ZIMErrorCodeMessageModuleFilePermissionDenied = 6000216,

    /// File size download exceeds limit.
    ZIMErrorCodeMessageModuleFileDownloadLimit = 6000218,

    /// An error occurred while sending an HTTP request to the server.
    ZIMErrorCodeMessageModuleFileHttpRequestServerError = 6000220,

    /// The message did not pass the review.
    ZIMErrorCodeMessageModuleAuditRejected = 6000221,

    /// Message auditing failed.
    ZIMErrorCodeMessageModuleAuditFailed = 6000222,

    /// The message custom pre-callback business audit did not pass.
    ZIMErrorCodeMessageModuleAuditCustomSentRejected = 6000230,

    /// Unable to send messages because the user has been muted.
    ZIMErrorCodeMessageModuleMessageMuted = 6000231,

    /// The cache file failed to open.
    ZIMErrorCodeMessageModuleCacheFileOpenFailed = 6000240,

    /// The cache file export or import is in progress.
    ZIMErrorCodeMessageModuleCacheFileExportOrImportIsInProgressCurrently = 6000241,

    /// The cache file can only import its own cache.
    ZIMErrorCodeMessageModuleCacheFileOnlyCanImportCacheOfOneself = 6000242,

    /// The cache file export failed.
    ZIMErrorCodeMessageModuleCacheFileExportFailed = 6000243,

    /// The cache file import failed.
    ZIMErrorCodeMessageModuleCacheFileImportFailed = 6000244,

    /// The cache file JSON parsing failed.
    ZIMErrorCodeMessageModuleCacheFileJsonParseFailed = 6000245,

    /// File request short connection error.
    ZIMErrorCodeMessageModuleFileConnectError = 6000251,

    /// File request encountered an HTTP error.
    ZIMErrorCodeMessageModuleFileHttpError = 6000252,

    /// File request encountered a certificate error.
    ZIMErrorCodeMessageModuleFileVerificationError = 6000253,

    /// Client file request error.
    ZIMErrorCodeMessageModuleFileClientError = 6000254,

    /// Url resource not found.
    ZIMErrorCodeMessageModuleFileUrlNotFound = 6000255,

    /// The server rejected the request, possibly due to insufficient permissions or unauthenticated identity.
    ZIMErrorCodeMessageModuleFileServerRejected = 6000256,

    /// The server has not implemented the requested capability, or the request protocol version is incompatible.
    ZIMErrorCodeMessageModuleFileServerUnsupported = 6000257,

    /// Call invitation error.
    ZIMErrorCodeMessageModuleCallError = 6000270,

    /// Call cancellation error.
    ZIMErrorCodeMessageModuleCancelCallError = 6000271,

    /// Call invitation background error.
    ZIMErrorCodeMessageModuleCallServerError = 6000272,

    /// User uninviter operation error.
    ZIMErrorCodeMessageModuleIsNotInvitor = 6000273,

    /// User non-invitee operation error.
    ZIMErrorCodeMessageModuleIsNotInvitee = 6000274,

    /// The call already has an error.
    ZIMErrorCodeMessageModuleCallAlreadyExists = 6000275,

    /// There is no error in the call.
    ZIMErrorCodeMessageModuleCallDoesNotExist = 6000276,

    /// Set the receipt message to read error.
    ZIMErrorCodeMessageModuleReceiptReadError = 6000277,

    /// I want to withdraw the message but the time limit has expired.
    ZIMErrorCodeMessageModuleMessageExceedsRevokeTime = 6000278,

    /// Tried to retract the message but it's been retracted.
    ZIMErrorCodeMessageModuleMessageHasBeenRevoked = 6000279,

    /// When a user sets or deletes a key in a message, the key has been set or deleted by the user. <br> Processing: Developers can pop-up prompt, or no special processing.
    ZIMErrorCodeMessageModuleMessageReactionTypeExisted = 6000280,

    /// When you initiate a call invitation, all invitees are not registered. <br> Solution: 1. Please check the registration status of the invitee. If the user to be invited has not yet registered, please register first. 2. If the user is registered, check whether the UserID in the invitee list is correct.
    ZIMErrorCodeMessageModuleCallInviteUserDoesNotExist = 6000281,

    /// Call the sendMessageReceiptsRead interface to set more than 10 messages to read at a time. Please reduce the number of incoming messages to less than 10.
    ZIMErrorCodeMessageModuleMessageReceiptLimit = 6000282,

    /// Note: The device that invokes the callJoin interface has called in advanced mode and is the primary device. No action is required.
    ZIMErrorCodeMessageModuleUserAlreadyInTheCall = 6000283,

    /// The sender has been added to the blacklist.
    ZIMErrorCodeMessageModuleSenderInBlacklist = 6000284,

    /// No corresponding operation authority.
    ZIMErrorCodeMessageModuleEditNoCorrespondingOperationAuthority = 6000285,

    /// The message has exceeded the edit time limit.
    ZIMErrorCodeMessageModuleMessageExceedsEditTime = 6000286,

    /// The number of pinned messages exceeds the limit.
    ZIMErrorCodeMessageModulePinMessageLimitExceeded = 6000287,

    /// Deleting the message for everyone exceeds the allowed valid time.
    ZIMErrorCodeMessageModuleDeleteMessageForEveryoneExceedsValidTime = 6000288,

    /// Room related operation error.
    ZIMErrorCodeRoomModuleCommonError = 6000301,

    /// Room operation background failed.
    ZIMErrorCodeRoomModuleServerError = 6000302,

    /// Room creation failed.
    ZIMErrorCodeRoomModuleCreateRoomError = 6000303,

    /// Room entry failed.
    ZIMErrorCodeRoomModuleJoinRoomError = 6000304,

    /// Failed to leave the room.
    ZIMErrorCodeRoomModuleLeaveRoomError = 6000306,

    /// Failed to query a room member.
    ZIMErrorCodeRoomModuleRoomMemberQueryFailed = 6000310,

    /// Failed to query room members.
    ZIMErrorCodeRoomModuleRoomMemberQueryFailedCompletely = 6000311,

    /// User has error in room.
    ZIMErrorCodeRoomModuleUserIsAlreadyInTheRoom = 6000320,

    /// User not in room error.
    ZIMErrorCodeRoomModuleUserIsNotInTheRoom = 6000321,

    /// The room does not exist.
    ZIMErrorCodeRoomModuleTheRoomDoesNotExist = 6000322,

    /// There are no errors in the room.
    ZIMErrorCodeRoomModuleTheRoomAlreadyExists = 6000323,

    /// The number of existing rooms has reached its limit.
    ZIMErrorCodeRoomModuleTheNumberOfExistingRoomsHasReachedLimit = 6000324,

    /// The number of added rooms reached the upper limit.
    ZIMErrorCodeRoomModuleTheNumberOfJoinedRoomsHasReachedLimit = 6000325,

    /// Try an interface such as createRoom, joinRoom, or enterRoom repeatedly, or perform an action on a room that is being connected. Please wait for return of room connection result returned by onRoomStateChanged before performing operations.
    ZIMErrorCodeRoomModuleTheRoomIsConnecting = 6000326,

    /// Room property operation failed.
    ZIMErrorCodeRoomModuleRoomAttributesCommonError = 6000330,

    /// The room properties operation failed completely.
    ZIMErrorCodeRoomModuleRoomAttributesOperationFailedCompletely = 6000331,

    /// The room properties operation part failed.
    ZIMErrorCodeRoomModuleRoomAttributesOperationFailedPartly = 6000332,

    /// Description Failed to query the room properties.
    ZIMErrorCodeRoomModuleRoomAttributesQueryFailed = 6000333,

    /// The number of room properties reached the upper limit.
    ZIMErrorCodeRoomModuleTheNumberOfRoomAttributesExceedsLimit = 6000334,

    /// The length of the room attribute Key reaches the upper limit. Procedure
    ZIMErrorCodeRoomModuleTheLengthOfRoomAttributeKeyExceedsLimit = 6000335,

    /// The length of the room attribute Value reached the upper limit. Procedure
    ZIMErrorCodeRoomModuleTheLengthOfRoomAttributeValueExceedsLimit = 6000336,

    /// Total length of room attribute reached the upper limit.
    ZIMErrorCodeRoomModuleTheTotalLengthOfRoomAttributesValueExceedsLimit = 6000337,

    /// Room room member attribute failed.
    ZIMErrorCodeRoomModuleRoomMemberAttributesCommonError = 6000350,

    /// The total length of the room member attribute reaches the upper limit.
    ZIMErrorCodeRoomModuleTheTotalLengthOfRoomMemberAttributesExceedsLimit = 6000351,

    /// The length of the room user attribute Key reached the upper limit.
    ZIMErrorCodeRoomModuleTheLengthOfRoomMemberAttributesKeyExceedsLimit = 6000352,

    /// The length of the room member attribute Value reached the upper limit. Procedure.
    ZIMErrorCodeRoomModuleTheLengthOfRoomMemberAttributesValueExceedsLimit = 6000353,

    /// The number of room member attributes reached the upper limit.
    ZIMErrorCodeRoomModuleTheMemberNumberOfRoomMemberAttributesExceedsLimit = 6000357,

    /// The push ID is invalid. Procedure.
    ZIMErrorCodeZpnsModulePushIDInvalid = 6000401,

    /// An error occurred during group-related operations.
    ZIMErrorCodeGroupModuleCommonError = 6000501,

    /// The group related background reported an error.
    ZIMErrorCodeGroupModuleServerError = 6000502,

    /// Failed to create a group. Procedure.
    ZIMErrorCodeGroupModuleCreateGroupError = 6000503,

    /// Failed to dissolve the group.
    ZIMErrorCodeGroupModuleDismissGroupError = 6000504,

    /// Failed to join the group.
    ZIMErrorCodeGroupModuleJoinGroupError = 6000505,

    /// Failed to leave the group.
    ZIMErrorCodeGroupModuleLeaveGroupError = 6000506,

    /// Failed to kick out a group member.
    ZIMErrorCodeGroupModuleKickOutGroupMemberError = 6000507,

    /// Failed to invite users to join the group.
    ZIMErrorCodeGroupModuleInviteUserIntoGroupError = 6000508,

    /// Failed to transfer the group master.
    ZIMErrorCodeGroupModuleTransferOwnerError = 6000509,

    /// Failed to update group information.
    ZIMErrorCodeGroupModuleUpdateGroupInfoError = 6000510,

    /// Failed to query group information.
    ZIMErrorCodeGroupModuleQueryGroupInfoError = 6000511,

    /// Failed to manipulate the group attribute.
    ZIMErrorCodeGroupModuleGroupAttributesOperationFailed = 6000512,

    /// Failed to query group attributes. Procedure
    ZIMErrorCodeGroupModuleGroupAttributesQueryFailed = 6000513,

    /// Description Failed to update group member information.
    ZIMErrorCodeGroupModuleUpdateGroupMemberInfoError = 6000514,

    /// Description Failed to query group member information.
    ZIMErrorCodeGroupModuleQueryGroupMemberInfoError = 6000515,

    /// Failed to query the group list. Procedure
    ZIMErrorCodeGroupModuleQueryGroupListError = 6000516,

    /// Description Failed to query the group member list.
    ZIMErrorCodeGroupModuleQueryGroupMemberListError = 6000517,

    /// The user is not in the group.
    ZIMErrorCodeGroupModuleUserIsNotInTheGroup = 6000521,

    /// The user is already in the group.
    ZIMErrorCodeGroupModuleMemberIsAlreadyInTheGroup = 6000522,

    /// The group does not exist.
    ZIMErrorCodeGroupModuleGroupDoesNotExist = 6000523,

    /// The group already exists.
    ZIMErrorCodeGroupModuleGroupAlreadyExists = 6000524,

    /// The group membership reaches the upper limit.
    ZIMErrorCodeGroupModuleGroupMemberHasReachedLimit = 6000525,

    /// The group property does not exist.
    ZIMErrorCodeGroupModuleGroupAttributeDoesNotExist = 6000526,

    /// Note: Create a group with a destroyed group ID. Use a different ID.
    ZIMErrorCodeGroupModuleGroupWithDismissed = 6000527,

    /// The number of group attributes reaches the upper bound error.
    ZIMErrorCodeGroupModuleTheNumberOfGroupAttributesExceedsLimit = 6000531,

    /// The group attribute Key length has reached the upper limit.
    ZIMErrorCodeGroupModuleTheLengthOfGroupAttributeKeyExceedsLimit = 6000532,

    /// The group attribute Value length has reached the upper limit.
    ZIMErrorCodeGroupModuleTheLengthOfGroupAttributeValueExceedsLimit = 6000533,

    /// The group attribute Value length has reached the upper limit.
    ZIMErrorCodeGroupModuleTheTotalLengthOfGroupAttributeValueExceedsLimit = 6000534,

    /// Group operation permission.
    ZIMErrorCodeGroupModuleGroupNoCorrespondingOperationAuthority = 6000541,

    /// Forbid to join the group.
    ZIMErrorCodeGroupModuleForbidJoinGroupError = 6000542,

    /// Need to apply to join the group.
    ZIMErrorCodeGroupModuleNeedApplyJoinGroupError = 6000543,

    /// Need to apply to invite to join the group.
    ZIMErrorCodeGroupModuleNeedApplyInviteGroupError = 6000544,

    /// Session operation error.
    ZIMErrorCodeConversationModuleCommonError = 6000601,

    /// Session background error.
    ZIMErrorCodeConversationModuleServerError = 6000602,

    /// There are no errors in the session.
    ZIMErrorCodeConversationModuleConversationDoesNotExist = 6000603,

    /// The session top list has reached its limit.
    ZIMErrorCodeConversationModuleConversationPinnedListReachedLimit = 6000604,

    /// Error opening database.
    ZIMErrorCodeDatabaseModuleOpenDatabaseError = 6000701,

    /// Error modifying database.
    ZIMErrorCodeDatabaseModuleModifyDatabaseError = 6000702,

    /// Error deleting database.
    ZIMErrorCodeDatabaseModuleDeleteDatabaseError = 6000703,

    /// Error selecting database.
    ZIMErrorCodeDatabaseModuleSeleteDatabaseError = 6000704,

    /// The database is not open.
    ZIMErrorCodeDatabaseModuleDbIsNotOpened = 6000710,

    /// The number of friends has reached the upper limit.
    ZIMErrorCodeFriendModuleFriendNumsLimit = 6000801,

    /// The friend application status is wrong.
    ZIMErrorCodeFriendModuleFriendApplicationStatusError = 6000802,

    /// The other party is already your friend.
    ZIMErrorCodeFriendModuleIsAlreadyYourFriend = 6000803,

    /// The other party is already in your blacklist.
    ZIMErrorCodeFriendModuleAlreadyAddToBlacklist = 6000804,

    /// Cannot add yourself to the blacklist.
    ZIMErrorCodeFriendModuleCannotAddSelfToBlacklist = 6000805,

    /// The other party has been removed from your blacklist.
    ZIMErrorCodeFriendModuleAlreadyDeleteFromBlacklist = 6000806,

    /// The other party is not in your blacklist.
    ZIMErrorCodeFriendModuleUserNotInBlacklist = 6000807,

    /// The blacklist list quantity has reached the upper limit.
    ZIMErrorCodeFriendModuleBlacklistListQuantityLimit = 6000808,

    /// The friend list has reached the upper limit.
    ZIMErrorCodeFriendModuleFriendOperationLimitExceeded = 6000809,

    /// Cannot add yourself to the friend list.
    ZIMErrorCodeFriendModuleCannotAddSelfToFriendList = 6000810,

    /// The other party is not registered.
    ZIMErrorCodeFriendModuleFriendAreUnregistered = 6000811,

    /// The other party is not your friend.
    ZIMErrorCodeFriendModuleNotYourFriend = 6000812,

    /// Cannot delete yourself.
    ZIMErrorCodeFriendModuleCannotDeleteSelf = 6000813,

    /// The friend application has expired.
    ZIMErrorCodeFriendModuleFriendApplicationExpired = 6000814,

    /// Failed to add to blacklist.
    ZIMErrorCodeFriendModuleAddBlacklistFail = 6000815,

    /// Failed to delete from blacklist.
    ZIMErrorCodeFriendModuleDelBlacklistFail = 6000816,

    /// The common error of the community operation.
    ZIMErrorCodeCommunityModuleCommonError = 6001001,

    /// The community operation server error.
    ZIMErrorCodeCommunityModuleServerError = 6001002,

    /// The community already exists.
    ZIMErrorCodeCommunityModuleCommunityAlreadyExists = 6001003,

    /// The community does not exist.
    ZIMErrorCodeCommunityModuleCommunityDoesNotExist = 6001004,

    /// The user is not in the community.
    ZIMErrorCodeCommunityModuleUserIsNotInCommunity = 6001005,

    /// The user is already in the community.
    ZIMErrorCodeCommunityModuleUserAlreadyInCommunity = 6001006,

    /// Community permission error.
    ZIMErrorCodeCommunityModuleCommunityAuthorityError = 6001007,

    /// The number of community attributes exceeds the limit.
    ZIMErrorCodeCommunityModuleCommunityAttributesSizeError = 6001008,

    /// The community attribute key length exceeds the limit.
    ZIMErrorCodeCommunityModuleCommunityAttributesKeyLengthError = 6001009,

    /// The community attribute value length exceeds the limit.
    ZIMErrorCodeCommunityModuleCommunityAttributesValueLengthError = 6001010,

    /// Cannot create a community that has already been dismissed.
    ZIMErrorCodeCommunityModuleCanNotCreateHasBeenDismissedCommunity = 6001011,

    /// The number of communities exceeds the limit.
    ZIMErrorCodeCommunityModuleCommunityCountLimit = 6001012,

    /// The community owner cannot quit the community.
    ZIMErrorCodeCommunityModuleCommunityOwnerCanNotQuitError = 6001031,

    /// The number of community members exceeds the limit.
    ZIMErrorCodeCommunityModuleCommunityMemberCountLimit = 6001032,

    /// Cannot kick yourself out of the community.
    ZIMErrorCodeCommunityModuleCommunityKickOutSelfError = 6001033,

    /// No permission to kick out community members.
    ZIMErrorCodeCommunityModuleKickOutCommunityMemberNoPermission = 6001034,

    /// Insufficient permission to kick out community members.
    ZIMErrorCodeCommunityModuleKickOutCommunityMemberInsufficientPermission = 6001035,

    /// All invited users do not exist.
    ZIMErrorCodeCommunityModuleCommunityInviteAllUsersNotExist = 6001036,

    /// This operation can only be performed by the community owner.
    ZIMErrorCodeCommunityModuleCommunityOperationOwnerOnly = 6001037,

    /// Cannot set a member's role to community owner.
    ZIMErrorCodeCommunityModuleSetCommunityMemberRoleOwnerInvalid = 6001038,

    /// Modifying your own community member role is not allowed.
    ZIMErrorCodeCommunityModuleSetCommunityMemberRoleSelfNotAllowed = 6001039,

    /// The channel already exists.
    ZIMErrorCodeCommunityModuleChannelAlreadyExists = 6001061,

    /// The channel does not exist.
    ZIMErrorCodeCommunityModuleChannelDoesNotExist = 6001062,

    /// Cannot create a channel that has already been dismissed.
    ZIMErrorCodeCommunityModuleCanNotCreateHasBeenDismissedChannel = 6001063,

    /// The number of channels exceeds the limit.
    ZIMErrorCodeCommunityModuleChannelCountLimit = 6001064,

    /// Cannot dismiss the general channel.
    ZIMErrorCodeCommunityModuleCanNotDismissGeneralChannel = 6001065,

    /// The channel does not belong to this community.
    ZIMErrorCodeCommunityModuleChannelIsNotInTheCommunity = 6001066,

    /// The muted member is not in this channel.
    ZIMErrorCodeCommunityModuleTheMutedMemberIsNotOnThisChannel = 6001067,

    /// The user has been visitor.
    ZIMErrorCodeCommunityModuleHasBeenVisitor = 6001081,

    /// The user is not visitor.
    ZIMErrorCodeCommunityModuleUserIsNotVisitor = 6001082,

    /// The community application does not exist.
    ZIMErrorCodeCommunityModuleApplyNotExists = 6001091,

    /// The community application has already been changed by another operation.
    ZIMErrorCodeCommunityModuleApplyAlreadyChanged = 6001092,

    /// The community application state does not allow this operation.
    ZIMErrorCodeCommunityModuleApplyStatusError = 6001093,

    /// Joining the community is forbidden (joinMode is Forbid).
    ZIMErrorCodeCommunityModuleForbidJoinCommunityError = 6001094,

    /// An application is required to join the community (joinMode is Auth).
    ZIMErrorCodeCommunityModuleNeedApplyJoinCommunityError = 6001095,

    /// The user's community application list is full.
    ZIMErrorCodeCommunityModuleApplyListFull = 6001096,

    /// There is already a waiting community application.
    ZIMErrorCodeCommunityModuleApplyDuplicatePending = 6001097,

};

NS_ASSUME_NONNULL_END
