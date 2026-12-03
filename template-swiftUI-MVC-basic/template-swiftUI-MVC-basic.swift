//
//  template_swiftUI_MVC_basic.swift
//  template_swiftUI_MVC_basic
//
//  Created by yottanote.com on 2026/12/03.
//

import SwiftUI
import FirebaseCore
import FirebaseAnalytics
import FirebaseCrashlytics

//FireBase
class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()

    return true
  }
}


@main
struct template_swiftUI_MVC_basic: App {

    // register app delegate for Firebase setup
     @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            //ContentView()
            ContentView().environmentObject(InitialsModel.shared)
                //.environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
