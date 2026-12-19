import UIKit
import WebKit

final class WebViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {

    private let homeURL = URL(string: "https://points-management-system.pocketbay.app/")!

    private var webView: WKWebView!
    private var progressView: UIProgressView!
    private var backButton: UIButton!
    private var reloadButton: UIButton!
    private var errorView: UIView!
    private var progressObservation: NSKeyValueObservation?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.93, green: 0.95, blue: 1.0, alpha: 1.0)
        setupWebView()
        setupProgress()
        setupFloatingButtons()
        setupErrorView()
        setupRefresh()
        loadHome()
    }

    private func setupWebView() {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.preferences.javaScriptCanOpenWindowsAutomatically = true
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.scrollView.bounces = true
        webView.allowsBackForwardNavigationGestures = true
        webView.backgroundColor = UIColor(red: 0.93, green: 0.95, blue: 1.0, alpha: 1.0)
        view.addSubview(webView)
        self.webView = webView
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupProgress() {
        let pv = UIProgressView(progressViewStyle: .default)
        pv.translatesAutoresizingMaskIntoConstraints = false
        pv.progressTintColor = UIColor(red: 0.36, green: 0.55, blue: 0.98, alpha: 1.0)
        pv.trackTintColor = UIColor.clear
        view.addSubview(pv)
        progressView = pv
        NSLayoutConstraint.activate([
            pv.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            pv.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pv.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            pv.heightAnchor.constraint(equalToConstant: 2.5)
        ])
        progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] _, _ in
            guard let self = self else { return }
            let p = self.webView.estimatedProgress
            self.progressView.setProgress(Float(p), animated: true)
            if p >= 1.0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    self.progressView.isHidden = true
                    self.progressView.setProgress(0, animated: false)
                }
            } else {
                self.progressView.isHidden = false
            }
        }
    }

    private func setupFloatingButtons() {
        let make: (String, Selector) -> UIButton = { symbol, action in
            let b = UIButton(type: .system)
            b.translatesAutoresizingMaskIntoConstraints = false
            b.setImage(UIImage(systemName: symbol), for: .normal)
            b.tintColor = UIColor(red: 0.20, green: 0.35, blue: 0.75, alpha: 1.0)
            b.backgroundColor = UIColor(white: 1, alpha: 0.72)
            b.layer.cornerRadius = 24
            b.layer.shadowColor = UIColor.black.cgColor
            b.layer.shadowOpacity = 0.18
            b.layer.shadowRadius = 8
            b.layer.shadowOffset = CGSize(width: 0, height: 3)
            b.addTarget(self, action: action, for: .touchUpInside)
            return b
        }
        backButton = make("chevron.backward.circle.fill", #selector(backTapped))
        reloadButton = make("arrow.clockwise.circle.fill", #selector(reloadTapped))
        backButton.isHidden = true
        view.addSubview(backButton)
        view.addSubview(reloadButton)
        NSLayoutConstraint.activate([
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            backButton.widthAnchor.constraint(equalToConstant: 48),
            backButton.heightAnchor.constraint(equalToConstant: 48),
            reloadButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            reloadButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            reloadButton.widthAnchor.constraint(equalToConstant: 48),
            reloadButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    private func setupErrorView() {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.backgroundColor = UIColor(red: 0.93, green: 0.95, blue: 1.0, alpha: 1.0)
        v.isHidden = true
        view.addSubview(v)
        errorView = v
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "网络连接失败\n请检查 Wi-Fi 或移动网络后重试"
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor(red: 0.25, green: 0.30, blue: 0.45, alpha: 1.0)
        v.addSubview(label)
        errorLabel = label
        let btn = UIButton(type: .system)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.setTitle("重新加载", for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        btn.backgroundColor = UIColor(red: 0.36, green: 0.55, blue: 0.98, alpha: 1.0)
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 12
        btn.contentEdgeInsets = UIEdgeInsets(top: 10, left: 22, bottom: 10, right: 22)
        btn.addTarget(self, action: #selector(reloadTapped), for: .touchUpInside)
        v.addSubview(btn)
        retryButton = btn
        NSLayoutConstraint.activate([
            v.topAnchor.constraint(equalTo: view.topAnchor),
            v.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            v.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            v.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            label.centerXAnchor.constraint(equalTo: v.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: v.centerYAnchor, constant: -30),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: v.leadingAnchor, constant: 32),
            label.trailingAnchor.constraint(lessThanOrEqualTo: v.trailingAnchor, constant: -32),
            btn.centerXAnchor.constraint(equalTo: v.centerXAnchor),
            btn.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 20)
        ])
    }

    private func setupRefresh() {
        let rc = UIRefreshControl()
        rc.addTarget(self, action: #selector(refreshTriggered), for: .valueChanged)
        webView.scrollView.refreshControl = rc
    }

    private func loadHome() {
        errorView.isHidden = true
        let request = URLRequest(url: homeURL, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 30)
        webView.load(request)
    }

    @objc private func backTapped() {
        if webView.canGoBack { webView.goBack() }
    }
    @objc private func reloadTapped() {
        errorView.isHidden = true
        webView.reload()
    }
    @objc private func refreshTriggered() {
        webView.reload()
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        errorView.isHidden = true
        progressView.isHidden = false
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        progressView.isHidden = true
        webView.scrollView.refreshControl?.endRefreshing()
        backButton.isHidden = !webView.canGoBack
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        progressView.isHidden = true
        webView.scrollView.refreshControl?.endRefreshing()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        progressView.isHidden = true
        webView.scrollView.refreshControl?.endRefreshing()
        let nsError = error as NSError
        if nsError.code == NSURLErrorCancelled { return }
        errorView.isHidden = false
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let url = navigationAction.request.url, let scheme = url.scheme, scheme == "http" || scheme == "https" {
            let host = url.host ?? ""
            let isPocketBay = host.contains("pocketbay.app")
            if navigationAction.navigationType == .linkActivated && !isPocketBay {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = navigationAction.request.url {
            UIApplication.shared.open(url)
        }
        return nil
    }
}
