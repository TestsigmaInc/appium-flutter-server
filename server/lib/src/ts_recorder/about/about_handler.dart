// ----- TESTSIGMA CHANGES START -----
import 'package:arcus_flutter_server/src/driver.dart';
import 'package:arcus_flutter_server/src/handler/request/no_session_command_handler.dart';
import 'package:arcus_flutter_server/src/handler/request/request_handler.dart';
import 'package:arcus_flutter_server/src/models/api/appium_response.dart';
import 'package:arcus_flutter_server/src/models/session.dart';
import 'package:flutter/foundation.dart';
import 'package:shelf/shelf.dart';

// Increase this value only when the recorder response shape changes.
// 2: the render_tree tunnel and ifNoneMatch.
// 3: page_source sends `lifecycle`, and does not wait for a frame while the app is paused or hidden.
const recorderApiVersion = 3;

// The about body. The HTTP route and the render_tree tunnel send the same body.
Map<String, dynamic> aboutBody() => {
      "recorderApi": recorderApiVersion,
      "serverVersion": FlutterDriver.instance.serverVersion,
      "sessionId": FlutterDriver.instance.getSession()?.sessionId,
      "platform": defaultTargetPlatform.name.toLowerCase(),
    };

// Tell the client that this app has the Testsigma recorder, and which version.
class AboutHandler extends RequestHandler implements NoSessionCommandHandler {
  AboutHandler(super.route);

  @override
  Future<AppiumResponse> handle(Request request) async {
    String? sessionId = FlutterDriver.instance.getSession()?.sessionId;
    return AppiumResponse(sessionId ?? Session.NO_ID, aboutBody());
  }
}
// ----- TESTSIGMA CHANGES END -----
