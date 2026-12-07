import Foundation
import WebKit

@MainActor
final class TokenExtractor: NSObject, ObservableObject {
    @Published var token: String?
    @Published var done = false
    @Published var progress = "افتح ديسكورد"

    lazy var web: WKWebView = {
        let cfg = WKWebViewConfiguration()
        cfg.websiteDataStore = .default()
        let w = WKWebView(frame: .zero, configuration: cfg)
        w.navigationDelegate = self
        w.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"
        return w
    }()

    func load() {
        web.load(URLRequest(url: URL(string: "https://discord.com/login")!))
    }

    func grab() {
        progress = "جاري الاستخراج..."
        let js = """
        (function(){
          try {
            var raw = window.localStorage.getItem('token');
            if (!raw) {
              var u = JSON.parse(window.localStorage.getItem('user_id') || 'null');
              return null;
            }
            var t = raw.replace(/^"|"$/g,'');
            if (t.startsWith('{')) { t = JSON.parse(t).token || ''; }
            return t;
          } catch(e){ return null; }
        })();
        """
        web.evaluateJavaScript(js) { [weak self] res, _ in
            guard let self else { return }
            let t = (res as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if t.count > 20, t != "null" {
                self.token = t; self.progress = "تم استخراج التوكن"
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            } else {
                self.progress = "ما لقى توكن — تأكد إنك مسجّل دخول كامل"
                UINotificationFeedbackGenerator().notificationOccurred(.error)
            }
        }
    }
}

extension TokenExtractor: WKNavigationDelegate {
    func webView(_ w: WKWebView, didFinish n: WKNavigation!) {
        progress = w.url?.path.contains("login") == true ? "سجّل دخولك ثم اضغط استخراج" : "اضغط استخراج التوكن"
    }
}
