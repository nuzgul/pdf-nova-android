package app.meedu.flutter_facebook_auth;

import android.content.Context;

import androidx.annotation.NonNull;

import com.facebook.FacebookSdk;

import java.util.List;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;
import io.flutter.plugin.common.PluginRegistry;

/**
 * FlutterFacebookAuthPlugin
 */
public class FlutterFacebookAuthPlugin implements FlutterPlugin, MethodCallHandler, ActivityAware {
    private static final String CHANNEL_NAME = "app.meedu/flutter_facebook_auth";
    // PDF NOVA patch: created on the first call instead of at plugin registration. Upstream builds it here, and
    // LoginManager.getInstance() requires an initialised SDK, so every app start had to initialise the Facebook SDK
    // (app-settings / gatekeeper requests to Meta) or log "Error registering plugin". See third_party/flutter_facebook_auth/PATCHES.md.
    private FacebookAuth facebookAuth;
    private Context context;
    private final PluginRegistry.ActivityResultListener resultListener =
            (requestCode, resultCode, data) -> facebookAuth != null && facebookAuth.resultDelegate.onActivityResult(requestCode, resultCode, data);
    private ActivityPluginBinding activityPluginBinding;

    /// The MethodChannel that will the communication between Flutter and native Android
    ///
    /// This local reference serves to register the plugin with the Flutter Engine and unregister it
    /// when the Flutter Engine is detached from the Activity
    private MethodChannel channel;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding flutterPluginBinding) {
        context = flutterPluginBinding.getApplicationContext();
        channel = new MethodChannel(flutterPluginBinding.getBinaryMessenger(), CHANNEL_NAME);
        channel.setMethodCallHandler(this);
    }

    // PDF NOVA patch: the SDK starts only when the app first talks to Facebook (the user tapped Continue with Facebook,
    // or signs out of a Facebook account). The manifest removes FacebookInitProvider and sets AutoInitEnabled=false.
    // Throws FacebookException when the build has no app id / client token.
    private FacebookAuth auth() {
        if (facebookAuth == null) {
            if (!FacebookSdk.isInitialized()) FacebookSdk.sdkInitialize(context);
            FacebookSdk.fullyInitialize();
            facebookAuth = new FacebookAuth();
        }
        return facebookAuth;
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull Result result) {
        final FacebookAuth facebookAuth;
        try {
            facebookAuth = auth();
        } catch (RuntimeException e) {
            if (call.method.equals("logOut")) result.success(null); // no SDK in this build: nothing to log out of
            else result.error("FAILED", e.getMessage(), null);
            return;
        }
        switch (call.method) {
            case "login":
                List<String> permissions = call.argument("permissions");
                String loginBehavior = call.argument("loginBehavior");
                String nonce = call.argument("nonce");
                facebookAuth.setLoginBehavior(loginBehavior);
                facebookAuth.login(this.activityPluginBinding.getActivity(), permissions, nonce, result);
                break;
            case "expressLogin":
                facebookAuth.expressLogin(this.activityPluginBinding.getActivity(), result);
                break;

            case "getAccessToken":
                facebookAuth.getAccessToken(result);
                break;

            case "getUserData":
                String fields = call.argument("fields");
                facebookAuth.getUserData(fields, result);
                break;

            case "logOut":
                facebookAuth.logOut(result);
                break;

            default:
                result.notImplemented();
        }
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
    }

    @Override
    public void onAttachedToActivity(@NonNull ActivityPluginBinding binding) {
        this.attachToActivity(binding);
    }

    @Override
    public void onDetachedFromActivityForConfigChanges() {
        disposeActivity();
    }

    @Override
    public void onReattachedToActivityForConfigChanges(@NonNull ActivityPluginBinding binding) {
        this.attachToActivity(binding);
    }

    @Override
    public void onDetachedFromActivity() {
        disposeActivity();
    }


    private void attachToActivity(ActivityPluginBinding binding) {
        this.activityPluginBinding = binding;
        activityPluginBinding.addActivityResultListener(resultListener);
    }

    private void disposeActivity() {
        activityPluginBinding.removeActivityResultListener(resultListener);
        activityPluginBinding = null;
    }

}
