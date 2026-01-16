# Quick Start Guide

## Prerequisites
- macOS with Xcode 14.0 or later
- iOS device or simulator running iOS 13.0+
- Groq API key (get one at https://console.groq.com)

## Setup (5 minutes)

### 1. Get Groq API Key
1. Visit https://console.groq.com
2. Sign up or log in
3. Navigate to API Keys section
4. Create a new API key
5. Copy the key

### 2. Configure Project
1. Open `VoiceKeyboardExtension/Config.swift`
2. Replace `YOUR_GROQ_API_KEY` with your actual API key:
   ```swift
   static let groqAPIKey = "gsk_your_actual_key_here"
   ```

### 3. Open in Xcode
```bash
cd VoiceKeyboard
open VoiceKeyboard.xcodeproj
```

### 4. Build and Run
1. Select your target device (iPhone or iPad)
2. Click the Run button (⌘R)
3. Wait for the app to install

### 5. Enable Keyboard
1. On your device, go to: **Settings → General → Keyboard → Keyboards**
2. Tap **"Add New Keyboard"**
3. Select **"VoiceKeyboard"**
4. Tap on **"VoiceKeyboard"** in the list
5. Enable **"Allow Full Access"** (required for API calls)
6. Confirm the permission

### 6. Use the Keyboard
1. Open any app (Messages, Notes, Safari, etc.)
2. Tap in a text field
3. Tap and hold the 🌐 globe icon on the keyboard
4. Select **"VoiceKeyboard"**
5. Press and hold the microphone button
6. Speak your message
7. Release the button
8. Wait for transcription (1-3 seconds)
9. Text appears automatically!

## Troubleshooting

### Keyboard doesn't appear
- Make sure you enabled it in Settings
- Restart the app after enabling
- Try switching keyboards with the globe icon

### "Microphone permission denied"
- Go to Settings → Privacy → Microphone
- Enable permission for the keyboard

### "Network error" or "API error"
- Check your internet connection
- Verify API key is correct
- Ensure "Allow Full Access" is enabled
- Check Groq API quota/limits

### No transcription
- Hold the button for at least 0.5 seconds
- Speak clearly into the microphone
- Check if another app is using the microphone

## Testing Checklist

- [ ] App installs successfully
- [ ] Keyboard appears in Settings
- [ ] Microphone permission granted
- [ ] "Allow Full Access" enabled
- [ ] Keyboard switches successfully
- [ ] Recording starts on press
- [ ] Recording stops on release
- [ ] Transcription completes
- [ ] Text inserts correctly
- [ ] Works in multiple apps

## Next Steps

- Read the full [README.md](README.md) for detailed documentation
- Check out [TECHNICAL_BLOG.md](TECHNICAL_BLOG.md) for implementation details
- Customize the keyboard in `KeyboardViewController.swift`
- Adjust settings in `Config.swift`

## Support

For issues or questions:
1. Check the README troubleshooting section
2. Review the technical blog for implementation details
3. Verify all setup steps were completed

## Demo Video Checklist

When recording your demo video, show:
1. ✅ Keyboard activation in Settings
2. ✅ Switching to custom keyboard
3. ✅ Press and hold to record
4. ✅ Visual feedback (red button, pulse animation)
5. ✅ Release button
6. ✅ Processing indicator
7. ✅ Text insertion
8. ✅ Multiple recordings in different apps
9. ✅ Error handling (e.g., too short recording)

## Development Tips

- Use a physical device for best results (microphone quality)
- Test in multiple apps (Messages, Notes, Safari, Mail)
- Monitor Xcode console for debug logs
- Check memory usage in Instruments
- Test with different accents and speaking speeds

Enjoy your voice-to-text keyboard! 🎤
