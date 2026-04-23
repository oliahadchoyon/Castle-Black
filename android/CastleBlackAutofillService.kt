package com.castleblack.app

import android.app.assist.AssistStructure
import android.os.CancellationSignal
import android.service.autofill.*
import android.view.autofill.AutofillId
import android.view.autofill.AutofillValue
import android.widget.RemoteViews
import android.app.PendingIntent
import android.content.Intent
import android.content.IntentSender
import android.widget.inline.InlinePresentationSpec
import java.util.regex.Pattern

/**
 * Castle Black AutoFill Service
 *
 * Register in AndroidManifest.xml:
 *
 * <service
 *   android:name=".CastleBlackAutofillService"
 *   android:exported="true"
 *   android:label="Castle Black"
 *   android:permission="android.permission.BIND_AUTOFILL_SERVICE">
 *   <intent-filter>
 *     <action android:name="android.service.autofill.AutofillService" />
 *   </intent-filter>
 *   <meta-data
 *     android:name="android.autofill"
 *     android:resource="@xml/autofill_service_config" />
 * </service>
 *
 * Also add to res/xml/autofill_service_config.xml:
 * <?xml version="1.0" encoding="utf-8"?>
 * <autofill-service xmlns:android="http://schemas.android.com/apk/res/android"
 *     android:settingsActivity="com.castleblack.app.MainActivity" />
 */
class CastleBlackAutofillService : AutofillService() {

    companion object {
        private val USERNAME_PATTERNS = listOf(
            Pattern.compile(".*user.*", Pattern.CASE_INSENSITIVE),
            Pattern.compile(".*email.*", Pattern.CASE_INSENSITIVE),
            Pattern.compile(".*login.*", Pattern.CASE_INSENSITIVE),
            Pattern.compile(".*name.*", Pattern.CASE_INSENSITIVE),
            Pattern.compile(".*account.*", Pattern.CASE_INSENSITIVE),
        )
        private val PASSWORD_PATTERNS = listOf(
            Pattern.compile(".*pass.*", Pattern.CASE_INSENSITIVE),
            Pattern.compile(".*pwd.*", Pattern.CASE_INSENSITIVE),
            Pattern.compile(".*secret.*", Pattern.CASE_INSENSITIVE),
        )
    }

    override fun onFillRequest(
        request: FillRequest,
        cancellationSignal: CancellationSignal,
        callback: FillCallback
    ) {
        val structure = request.fillContexts.last().structure
        val packageName = structure.activityComponent.packageName
        
        // Parse the view hierarchy to find username/password fields
        val fields = mutableMapOf<String, AutofillId?>()
        parseStructure(structure, fields)
        
        val usernameId = fields["username"]
        val passwordId = fields["password"]
        
        if (usernameId == null && passwordId == null) {
            callback.onSuccess(null)
            return
        }

        // Build the authentication intent (opens Castle Black to select credential)
        val authIntent = Intent(this, MainActivity::class.java).apply {
            putExtra("autofill_mode", true)
            putExtra("target_package", packageName)
            putExtra("has_username_field", usernameId != null)
            putExtra("has_password_field", passwordId != null)
            if (usernameId != null) putExtra("username_autofill_id", usernameId)
            if (passwordId != null) putExtra("password_autofill_id", passwordId)
        }

        val intentSender: IntentSender = PendingIntent.getActivity(
            this, 1001, authIntent,
            PendingIntent.FLAG_CANCEL_CURRENT or PendingIntent.FLAG_MUTABLE
        ).intentSender

        // Build presentation view (shown in autofill dropdown)
        val presentation = RemoteViews(packageName, android.R.layout.simple_list_item_1).apply {
            setTextViewText(android.R.id.text1, "🏰 Castle Black - Tap to fill")
        }

        val fillResponseBuilder = FillResponse.Builder()

        // Add authentication dataset (user must unlock first)
        val authDatasetBuilder = Dataset.Builder()
        if (usernameId != null) {
            authDatasetBuilder.setValue(usernameId, null, presentation)
        }
        if (passwordId != null) {
            authDatasetBuilder.setValue(passwordId, null, presentation)
        }
        authDatasetBuilder.setAuthentication(intentSender)

        fillResponseBuilder.addDataset(authDatasetBuilder.build())

        // Save info - offer to save new credentials
        val saveBuilder = SaveInfo.Builder(
            SaveInfo.SAVE_DATA_TYPE_USERNAME or SaveInfo.SAVE_DATA_TYPE_PASSWORD,
            arrayOfNulls<AutofillId>(0).also { arr ->
                listOfNotNull(usernameId, passwordId).toTypedArray()
            }
        )
        fillResponseBuilder.setSaveInfo(saveBuilder.build())

        callback.onSuccess(fillResponseBuilder.build())
    }

    override fun onSaveRequest(request: SaveRequest, callback: SaveCallback) {
        // User wants to save a new credential - launch save flow in Castle Black
        val structure = request.fillContexts.last().structure
        val packageName = structure.activityComponent.packageName
        
        val saveIntent = Intent(this, MainActivity::class.java).apply {
            putExtra("save_credential_mode", true)
            putExtra("source_package", packageName)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(saveIntent)
        callback.onSuccess()
    }

    private fun parseStructure(
        structure: AssistStructure,
        fields: MutableMap<String, AutofillId?>
    ) {
        for (i in 0 until structure.windowNodeCount) {
            parseViewNode(structure.getWindowNodeAt(i).rootViewNode, fields)
        }
    }

    private fun parseViewNode(
        node: AssistStructure.ViewNode,
        fields: MutableMap<String, AutofillId?>
    ) {
        val hints = node.autofillHints
        val viewId = node.idEntry?.lowercase() ?: ""
        val hint = node.hint?.lowercase() ?: ""
        val autofillId = node.autofillId

        when {
            hints?.contains(android.view.View.AUTOFILL_HINT_USERNAME) == true ||
            hints?.contains(android.view.View.AUTOFILL_HINT_EMAIL_ADDRESS) == true ||
            USERNAME_PATTERNS.any { it.matcher(viewId).matches() || it.matcher(hint).matches() } -> {
                fields["username"] = autofillId
            }
            hints?.contains(android.view.View.AUTOFILL_HINT_PASSWORD) == true ||
            node.inputType and android.text.InputType.TYPE_TEXT_VARIATION_PASSWORD != 0 ||
            PASSWORD_PATTERNS.any { it.matcher(viewId).matches() || it.matcher(hint).matches() } -> {
                fields["password"] = autofillId
            }
        }

        for (i in 0 until node.childCount) {
            parseViewNode(node.getChildAt(i), fields)
        }
    }
}