import Foundation
import UIKit
import WebKit
import Capacitor
import StoreKit

/// SoapOnceBridgePlugin — iOS counterpart of the Android shell's native
/// surface for SoapOnce: Soap & Candle Log: `AndroidBridge` (setSubScreen,
/// openStore for the sibling-tools card, saveTextFile / saveBlob for the
/// export path) + `ReviewBridge` (Play In-App Review). A document-start
/// user script defines these objects with the exact JS-facing
/// names/signatures the shipped web core calls. SoapOnce on iOS is a
/// $1.99 PAID-UPFRONT app with NO in-app purchases: the binary is the
/// UNLOCKED build (entitlement pinned true in the web core), so this
/// plugin ships NO StoreKit purchase code and NO BillingBridge — there
/// is nothing to buy, restore, or unlock; every feature is included.
/// Core bridge enumeration (grep of the filed Android vc1 core,
/// 2026-12-31): AndroidBridge.setSubScreen, AndroidBridge.openStore,
/// ReviewBridge.requestReview — all implemented here. saveTextFile /
/// saveBlob are also provided (share sheet) and blob-anchor downloads
/// are intercepted exactly like the Android shell's BLOB_SHIM, so the
/// core's CSV export / backup downloads land on the share sheet.
/// getInstallInfo is provided for Android-shell contract parity.
/// openStore hands a sibling's package to the App Store: the sibling
/// names are not bundle IDs on iOS, so the native side opens an App
/// Store search for the sibling's slug (the fleet pattern); our own
/// package maps to SKStoreReviewController like the Android review
/// fallback. ReviewBridge.requestReview maps to
/// SKStoreReviewController, with the result pushed through
/// `window.__onReviewResult` like the Android shell. Safe-area insets
/// are pushed through `window.__setInsets`, mirroring the Android
/// shell's CSS-var transport.
@objc(SoapOnceBridgePlugin)
public class SoapOnceBridgePlugin: CAPPlugin, CAPBridgedPlugin {

    public let identifier = "SoapOnceBridgePlugin"
    public let jsName = "SoapOnceBridge"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "openStore", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "saveTextFile", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "saveBlob", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "reviewRequest", returnType: CAPPluginReturnPromise)
    ]

    private static let shimJS = #"""
(function(){
  if (window.AndroidBridge) return;
  function plugin(){ return window.Capacitor && window.Capacitor.Plugins && window.Capacitor.Plugins.SoapOnceBridge; }
  function callNative(name, opts){ var p = plugin(); if (p && p[name]) { try { var r = p[name](opts || {}); if (r && r.catch) r.catch(function(){}); } catch(e){} } }
  var fiKey = 'soaponce_ios_first_install';
  var fi = 0;
  try { fi = parseInt(localStorage.getItem(fiKey) || '0', 10) || 0; if (!fi) { fi = Date.now(); localStorage.setItem(fiKey, String(fi)); } } catch(e){ fi = Date.now(); }
  window.__soInstallInfo = JSON.stringify({firstInstallTime: fi, lastUpdateTime: fi});
  window.AndroidBridge = {
    setSubScreen: function(sub){ window.__soSubScreen = sub; },
    openStore: function(pkg){ callNative('openStore', {pkg: pkg || ''}); },
    saveTextFile: function(name, content){ callNative('saveTextFile', {name: name || 'export.txt', content: content || ''}); },
    saveBlob: function(b64, name){ callNative('saveBlob', {base64: b64 || '', name: name || 'export.txt'}); },
    getInstallInfo: function(){ return window.__soInstallInfo; }
  };
  window.Android = window.AndroidBridge;
  window.ReviewBridge = {
    requestReview: function(){ callNative('reviewRequest', {}); }
  };
  // Blob-download shim — mirrors the Android shell's BLOB_SHIM:
  // intercept <a download> clicks on blob: URLs and hand the bytes
  // to native for the share sheet.
  function blobToB64(blob, cb){ var r = new FileReader(); r.onload = function(){ cb((r.result || '').split(',')[1] || ''); }; r.readAsDataURL(blob); }
  document.addEventListener('click', function(e){
    var a = e.target && e.target.closest ? e.target.closest('a[download]') : null;
    if (!a) return;
    var href = a.getAttribute('href') || '';
    if (href.indexOf('blob:') === 0) {
      e.preventDefault();
      fetch(href).then(function(r){ return r.blob(); }).then(function(b){
        blobToB64(b, function(b64){ try { window.AndroidBridge.saveBlob(b64, a.getAttribute('download') || 'export.txt'); } catch(x){} });
      }).catch(function(){});
    }
  }, true);
  // Safe-area insets -> the page's __setInsets transport (Android parity).
  function probeInsets(){ try {
    var d = document.createElement('div');
    d.style.cssText = 'position:fixed;top:0;left:0;width:0;visibility:hidden;padding-top:env(safe-area-inset-top,0px);padding-bottom:env(safe-area-inset-bottom,0px)';
    (document.documentElement || document.body).appendChild(d);
    var cs = getComputedStyle(d);
    var t = parseFloat(cs.paddingTop) || 0, b = parseFloat(cs.paddingBottom) || 0;
    d.remove();
    if (window.__setInsets) window.__setInsets(Math.round(t), Math.round(b));
  } catch(e){} }
  document.addEventListener('DOMContentLoaded', function(){ probeInsets(); setTimeout(probeInsets, 600); });
  window.addEventListener('resize', probeInsets);
})();
"""#

    override public func load() {
        if let webView = bridge?.webView {
            webView.configuration.userContentController.addUserScript(
                WKUserScript(source: SoapOnceBridgePlugin.shimJS, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        }
        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    @objc private func appDidBecomeActive() {
        eval("window.__onNativeResume&&window.__onNativeResume()")
    }

    private func eval(_ js: String) {
        DispatchQueue.main.async { [weak self] in
            self?.bridge?.webView?.evaluateJavaScript(js, completionHandler: nil)
        }
    }

    // MARK: - AndroidBridge.openStore (sibling tools card)

    @objc func openStore(_ call: CAPPluginCall) {
        let pkg = call.getString("pkg") ?? ""
        DispatchQueue.main.async {
            if pkg == Bundle.main.bundleIdentifier {
                if let scene = self.bridge?.viewController?.view.window?.windowScene {
                    SKStoreReviewController.requestReview(in: scene)
                }
            } else if !pkg.isEmpty {
                let term = pkg.split(separator: ".").last.map(String.init) ?? pkg
                if let url = URL(string: "https://apps.apple.com/search?term=\(term)") {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
            }
        }
        call.resolve()
    }

    // MARK: - File export (share sheet)

    private func presentShare(items: [Any], _ call: CAPPluginCall) {
        DispatchQueue.main.async { [weak self] in
            guard let vc = self?.bridge?.viewController else { call.resolve(); return }
            let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
            if let pop = activity.popoverPresentationController {
                pop.sourceView = vc.view
                pop.sourceRect = CGRect(x: vc.view.bounds.midX, y: vc.view.bounds.midY, width: 0, height: 0)
            }
            vc.present(activity, animated: true, completion: nil)
            call.resolve()
        }
    }

    @objc func saveTextFile(_ call: CAPPluginCall) {
        let name = call.getString("name") ?? "export.txt"
        let content = call.getString("content") ?? ""
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try content.write(to: url, atomically: true, encoding: .utf8)
            presentShare(items: [url], call)
        } catch {
            presentShare(items: [content], call)
        }
    }

    @objc func saveBlob(_ call: CAPPluginCall) {
        let name = call.getString("name") ?? "export.txt"
        let base64 = call.getString("base64") ?? ""
        guard let data = Data(base64Encoded: base64) else {
            presentShare(items: [base64], call)
            return
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try data.write(to: url, options: .atomic)
            presentShare(items: [url], call)
        } catch {
            call.resolve()
        }
    }

    // MARK: - ReviewBridge (gated in-app review prompt)

    @objc func reviewRequest(_ call: CAPPluginCall) {
        DispatchQueue.main.async { [weak self] in
            if let scene = self?.bridge?.viewController?.view.window?.windowScene {
                SKStoreReviewController.requestReview(in: scene)
            }
            self?.eval("window.__onReviewResult&&window.__onReviewResult(true)")
        }
        call.resolve()
    }
}
