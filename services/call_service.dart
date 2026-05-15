import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';
import '../utils/zego_config.dart';

class CallService {
  static bool _initialized = false;

  static void init(String userId, String userName) {
    if (_initialized) return;

    ZegoUIKitPrebuiltCallInvitationService().init(
      appID: ZegoConfig.appId,
      appSign: ZegoConfig.appSign,
      userID: userId,
      userName: userName,
      plugins: [
        ZegoUIKitSignalingPlugin(),
      ],
    );

    _initialized = true;
  }

  static void uninit() {
    ZegoUIKitPrebuiltCallInvitationService().uninit();
    _initialized = false;
  }
}
