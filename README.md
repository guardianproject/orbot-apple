#  Orbot iOS / macOS

Torifies your iOS / macOS device running iOS 15 or macOS 11 and newer.

Find links to official releases, beta tests etc. here: https://orbot.app/download

Provides a "VPN" which tunnels all your device network traffic through Tor.

- Supports Obfs4 and Snowflake bridges, fully configurable.
- Supports Onion v3 service authentication.
- Supports Tor's `EntryNodes`, `ExitNodes`, `ExcludeNodes` and `StrictNodes` options.
- Tor 0.4.9.5
- OpenSSL 3.6.1
- Lyrebird 0.8.1 (Obfs4proxy)
- Snowflake 2.11.0
- leaf 0.12.0


## Build

### Prerequisites:
- MacOS Sonoma or later
- Xcode 15 or later
- [Homebrew](https://brew.sh)

```sh
brew install cocoapods bartycrouch fastlane rustup-init automake autoconf libtool gettext cmake
rustup-init -y
rustup target add aarch64-apple-ios aarch64-apple-ios-sim x86_64-apple-ios aarch64-apple-darwin x86_64-apple-darwin
cargo install cbindgen
git clone git@github.com:guardianproject/orbot-apple.git
cd orbot-apple
git submodule update --init --recursive
pod update
leaf-ffi-orbot/build-leaf.sh
open Orbot.xcworkspace
```

Configure your code signing credentials in [`Config.xcconfig`](Shared/Config.xcconfig)!

You will need to manually create App IDs, a group ID, and profiles.

[Network Extensions](https://developer.apple.com/documentation/networkextension)
can only run on real devices, not in the simulator.


## Localization

Localization is done with [BartyCrouch](https://github.com/Flinesoft/BartyCrouch),
licensed under [MIT](https://github.com/Flinesoft/BartyCrouch/blob/main/LICENSE).

Just add new `NSLocalizedStrings` calls to the code. After a build, they will 
automatically show up in [`Localizable.strings`](Shared/en.lproj/Localizable.strings).

Don't use storyboard and xib file localization. That just messes up everything.
Localize these by explicit calls in the code.


## IPC / Use with Other Apps

Orbot *iOS* registers to handle the scheme `orbot` and associates the domain https://orbot.app.

Using the associated domain is preferred, as it protects against other apps trying 
to hijack the `orbot` scheme and it provides a nice fallback for users who don't 
have Orbot installed, yet.

The following URIs are available to interact with Orbot from other apps:

- `https://orbot.app/rc/show` OR `orbot:show` 
  Will just start the Orbot app.
  
- `https://orbot.app/rc/start` OR `orbot:start`
  Will start the Network Extension, if not already started. 
  (NOTE: There's no "stop" for security reasons!)

- `https://orbot.app/rc/show/settings` OR `orbot:show/settings`
  Will show the `SettingsViewController`, where users can edit their Tor configuration.

- `https://orbot.app/rc/show/bridges` OR `orbot:show/bridges`
  Will show the `BridgeConfViewController`, where users can change their bridge configuration.

- `https://orbot.app/rc/show/auth` OR `orbot:show/auth`
  Will show the `AuthViewController`, where users can edit their v3 onion service authentication tokens.

- `https://orbot.app/rc/add/auth?url=http%3A%2F%2Fexample23472834zasd.onion&key=12345678examplekey12345678`
  OR `orbot:add/auth?url=http%3A%2F%2Fexample23472834zasd.onion&key=12345678examplekey12345678`
  Will show the `AuthViewController`, which will display a prefilled "Add" dialog.
  The user can then add that auth key.
  You don't need to provide all pieces. E.g. for the URL the second-level domain would be enough.
  Orbot will do its best to sanitize the arguments.
  
- `https://orbot.app/rc/request/token?app-id=com.example.Myapp&app-name=My%20App&need-bypass=true&callback=https%3A%2F%2Fmyapp.example.com%2Fauth&fallback=myapp%3Aauth` OR `orbot:request/token?app-id=com.example.Myapp&app-name=My%20App&need-bypass=true&callback=https%3A%2F%2Fmyapp.example.com%2Fauth&fallback=myapp%3Aauth`
  Will show the `ApiAccessViewController` with the information given, so the user can decide if they want to give your app API access to Orbot iOS.
  You can provide 2 callback URLs. `callback` will be tried first. Use this with a [unversal links](https://developer.apple.com/documentation/xcode/supporting-universal-links-in-your-app), if you have your app registered with one.
  In case the `callback` URL doesn't work (sometimes, the universal link registration on devices fail, mostly when your domain is not reachable during app install), you can provide a second URL as `fallback`.
  Use `fallback` with a custom scheme handler URL in that case.
  You will need to register either a custom scheme or a universal link or both with your app in order for the user to get redirected automatically to your app and your app to receive the token.
  If you cannot provide any, your users will need to copy/paste the access token.
  Also note, that the `ApiAccessViewController` is hidden, as long as there are no registered apps. And registration can only be triggered via these URLs. There's no completely manual way for users to allow your app access.
  Why do we provide `callback` and `fallback`? Because universal links are more secure: They need a `.well-known/apple-app-site-association` file on your server, so only your own app will ever be able to register the universal link handling. But the registration process can break sometimes: If the device cannot reach your domain during app install (e.g. because it's censored), the universal link can not be handled by your app. There's no mechanism to force retry of this registration. Custom scheme handlers are therefore more stable, as they require no registration process, but any app can register your custom scheme, too. So there might be collisions, and there's no guarantees about which app wins. So, the most safe and secure way is to provide both, with universal links tried first.
  
You can call these URIs like this:

```swift
	UIApplication.shared.open(URL(string: "https://orbot.app/rc/start")!)
```

But you better use [OrbotKit](https://github.com/guardianproject/orbotkit), which helps you with these!


## Direct Dependencies

- [leaf](https://github.com/eycorsican/leaf), licensed under [Apache 2.0](https://github.com/eycorsican/leaf/blob/master/LICENSE)
- [Tor.framework](https://github.com/iCepa/Tor.framework), licensed under [MIT](https://github.com/iCepa/Tor.framework/blob/master/LICENSE)
- [IPtProxyUI](https://github.com/tladesignz/IPtProxyUI-ios), licensed under [MIT](https://github.com/tladesignz/IPtProxyUI-ios/blob/master/LICENSE)
- [ReachabilitySwift](https://github.com/ashleymills/Reachability.swift), licensed under [MIT](https://github.com/ashleymills/Reachability.swift/blob/master/LICENSE)
- [Eureka](https://github.com/xmartlabs/Eureka), licensed under [MIT](https://github.com/xmartlabs/Eureka/blob/master/LICENSE)


## Acknowledgements

These people helped with translations. Thank you so much, folks!
You can help, too! https://localizationlab.weblate.cloud/projects/orbot-ios-mac-os/

- French: 
  yahoe.001, Guirlandia

- Russian:
  ViktorOnlin, ktchr, Ifti, Pihjun, ZiPERR, anm, dianazryn, foxing29, keelzhanke,
  neocaching, sloncocs, userNameIsBoris, emedvedev, ktchr

- Spanish:
  Fabiola.mauriceh, Aetheria, Fitoschido, Maria_Jose, NorwegianFox, cacu, kodachi,
  lenazun, m_rey, nosense, strel, supermigue2000, vareli, zakooch, Elos, antonela_,
  arielbarbosa, emmapeel

- Ukrainian:
  Kataphan, Herenko, MykolaBubelich, Pihjun, gr3ttle, lyubomyr

- Arabic:
  AboShanab, BNasr, Bild96, Hujairi, Israel.K, LU_er, MissPeace, Souffex, 
  ahmedessamdev, nouribram, zer0x, mada19

- Croatian:
  paranatox, tomislav.capan, milotype
  
- Spanish (Cuba)
  raulitopatry, kata91
  
- Portuguese (Brazil)
  Bk__13, CRCF, CypherZnnb, MarvinSilc, cauan_zorzenon, darkcrystal, eduaddadbr, 
  leovasone, rdd15, shazaum, vic.toria, vmattos, Communia, nopum
  
- Korean
  kimjuho


## Tech Stuff

Figma template used to create rounded MacOS icons:
https://www.figma.com/community/file/857303226040719059

### How to use experimental Onionmasq/Arti
- Change the reference to Tor in the Podfile to `Tor/Onionmasq` and use the `:git` master or download 
  into another directory and reference that. Run `pod update` after that.
- Change the key `NSExtensionPrincipalClass` from `$(PRODUCT_MODULE_NAME).LeafPTProvider` 
  to `$(PRODUCT_MODULE_NAME).OnionmasqPTProvider` in `TorVPN/Info.plist` and/or `TorVPN Mac/Info.plist`.
- Configure your code signing credentials in [`Config.xcconfig`](Shared/Config.xcconfig).

=> You should be good to go. 

Look out for `USE_ONIONMASQ` references in the code: there you'll find the 
special handling necessary for Onionmasq.

NOTE: No bridge support, yet! iOS 50 MB memory limit might crash Onionmasq. 
There's no limit on macOS. 


## Further reading

https://tordev.guardianproject.info


## Author, License

Benjamin Erhart, [Die Netzarchitekten e.U.](https://die.netzarchitekten.com)

Under the authority of [Guardian Project](https://guardianproject.info)
with friendly support from [The Tor Project](https://torproject.org).

Licensed under [MIT](LICENSE).

Artwork taken from [Orbot Android](https://github.com/guardianproject/orbot),
licensed under [BSD-3](https://github.com/guardianproject/orbot/blob/master/LICENSE).
