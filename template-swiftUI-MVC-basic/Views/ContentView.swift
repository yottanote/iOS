//
//  ContentView.swift
//  template_swiftUI_MVC_basic
//
//  Created by yottanote.com on 2023/05/07.
//

import SwiftUI
import CoreData

import GoogleMobileAds
import AppTrackingTransparency
import AdSupport
//GDPR
import UserMessagingPlatform

struct ContentView: View {

    var body: some View {
        //NavigationView
        NavigationView {
            //GeometryReader
            GeometryReader {wholeGeometry in
                _ContentView(wholeGeometry: wholeGeometry)
            }
            //ナビケーションバー非表示(iOS15用)
            .navigationBarHidden(true)
            .navigationBarTitle("", displayMode: .inline)
        //}
        //iPad対応
        }.navigationViewStyle(.stack)

    }
}

//GeometryReaderとAppStorageを分離
struct _ContentView: View {

    var wholeGeometry: GeometryProxy
    
    //初期値
    @AppStorage("CalcMode") var calcMode = calcModeInitial
    @AppStorage("DisplayViewMode") var displayViewMode = displayViewModeInitial
    //数値の色
    @AppStorage("NumericColorNum") var numericColorNum = numericColorSelectedInitial
    
    //ボタン名(動的に変わる)
    @EnvironmentObject var initials: InitialsModel

    //GDPR
    @State private var isMobileAdsStartCalled = false
    @State private var hasViewAppeared = false
    private let formViewControllerRepresentable = FormViewControllerRepresentable()
    
    //View
    var body: some View {
        //ZStack
        ZStack {
            Color.black
                    //.frame(width: wholeGeometry.size.width - wholeGeometry.safeAreaInsets.leading - wholeGeometry.safeAreaInsets.trailing,
                    //       height: wholeGeometry.size.height - wholeGeometry.safeAreaInsets.top - wholeGeometry.safeAreaInsets.bottom)
                    .edgesIgnoringSafeArea(.bottom)
            //WholeView
            VStack(spacing: 1){
                //HeaderView
                HeaderView(wholeGeometry: wholeGeometry, calcMode: $calcMode, displayViewMode: $displayViewMode)
                //.background(Color.green)
                //HeaderView end
                //DisplayView
                Spacer()
                //.background(Color.blue)
                DisplayView(wholeGeometry: wholeGeometry, calcMode: $calcMode, displayViewMode: $displayViewMode)
                //DisplayView end
                //Spacer()
                //InputOutputView
                InputOutputView(wholeGeometry: wholeGeometry, calcMode: $calcMode)
                //InputOutputView end
                //PickersView
                PickersView(wholeGeometry: wholeGeometry, numericColorNum: $numericColorNum)
                //PickersView end
                //広告
                GoogleAdBannerTestView()
                //GoogleAdBannerView()
                //広告 end
                //ButtonsView
                ButtonsView(wholeGeometry: wholeGeometry,calcMode: $calcMode)
                //ButtonsView end
                //FooterView(AdView)
                VStack(alignment: .center, spacing: 1){
                }
                
                //FooterView(AdView) end
            }
            //動的に表示が変わる
            .environmentObject(initials)
            //WholeView end
        }
        .background{
            Color.gray
            
            //GDPR
            // Add the ViewControllerRepresentable to the background so it
            // doesn't influence the placement of other views in the view hierarchy.
            formViewControllerRepresentable
              .frame(width: .zero, height: .zero)
        }
        //GDPR
        .onAppear {
            //Testingの為コメントアウト
            
          // Gather consent only the first time the view appears.
          guard !hasViewAppeared else { return }
          hasViewAppeared = true

          // Create a UMPRequestParameters object.
            let parameters = RequestParameters()
          // Set tag for under age of consent. false means users are not under age
            
            //testing
            /*
            let debugSettings = DebugSettings()
            //iphone se test
            //debugSettings.testDeviceIdentifiers = ["デバイスID"]
            //iphone 13 test
            debugSettings.testDeviceIdentifiers = ["デバイスID"];
            //EU
            //debugSettings.geography = .EEA
            //US
            debugSettings.geography = .regulatedUSState
            parameters.debugSettings = debugSettings
            */
             //testing end
            
          // of consent.
            parameters.isTaggedForUnderAgeOfConsent = false

          // Request an update for the consent information.
            ConsentInformation.shared.requestConsentInfoUpdate(with: parameters) {
             (requestConsentError) in

                if let consentError = requestConsentError {
                  // Consent gathering failed.
                  return print("Error: \(consentError.localizedDescription)")
                }

                ConsentForm.loadAndPresentIfRequired(from:
                  formViewControllerRepresentable.viewController) { loadAndPresentError in

                    if let consentError = loadAndPresentError {
                      // Consent gathering failed.
                      return print("Error: \(consentError.localizedDescription)")
                    }

                    // Consent gathering completed.
                    if ConsentInformation.shared.canRequestAds {
                      startGoogleMobileAdsSDK()
                    }
                }
            }
            // Check if you can initialize the Google Mobile Ads SDK in parallel
            // while checking for new consent information. Consent obtained in
            // the previous session can be used to request ads.
            if ConsentInformation.shared.canRequestAds {
              startGoogleMobileAdsSDK()
            }
            
            //Testingのためのコメントアウト終わり
            //Testing<UMP SDK>取得コード
            /*
            let consentInfo = UMPConsentInformation.sharedInstance
            // UMPRequestParametersクラスのインスタンスを作成
            let parameters = UMPRequestParameters()
            // requestConsentInfoUpdateメソッドを呼び出す
            consentInfo.requestConsentInfoUpdate(with: parameters) { error in
                // エラーがあればログに出力する
                if let error = error {
                    NSLog("同意情報の更新に失敗しました: \(error.localizedDescription)")
                } else {
                    // エラーがなければログに出力する
                    NSLog("同意情報の更新に成功しました")
                }
            }
             */
            //Testing<UMP SDK>取得コード end
            //Testing reset
            //UMPConsentInformation.sharedInstance.reset()
            //Testinf reset end

        }
        //onAppear end
        //GDPR end
        //AdMobトラッキング要求 iOS15・App名.swiftで動く
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            if ATTrackingManager.trackingAuthorizationStatus == .notDetermined {
                ATTrackingManager.requestTrackingAuthorization(completionHandler: { status in })
            }
        }
        //ZStack end
    }
    //View end
    //GDPR
    private func startGoogleMobileAdsSDK() {
      guard !isMobileAdsStartCalled else { return }

      isMobileAdsStartCalled = true

      // Initialize the Google Mobile Ads SDK.
      //GADMobileAds.sharedInstance().start()
        //new version対応
        MobileAds.shared.start()

        //リワード広告が必要なら以下のコメントを外して続きのソース作る
       // GADInterstitialAd.load(...)
    }
    //GDPR end
}
//_ContentView end

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            let localizationIds = ["en", "ja","ru"]
            ForEach(localizationIds, id: \.self) { id in
                ContentView()
                    .environmentObject(InitialsModel.shared)
                    .previewDisplayName("Localized - \(id)")
                    .environment(\.locale, .init(identifier: id))
            }
        }
    }
}
