// --- UI & Layout ---
user_pref("sidebar.verticalTabs", true);
user_pref("sidebar.revamp", true);
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true); // Enable userChrome.css
user_pref("browser.startup.page", 3); // Restore previous session on startup
user_pref("browser.tabs.warnOnClose", false);
user_pref("browser.aboutConfig.showWarning", false);

// Always show the Bookmarks Toolbar ("always", "never", or "newtab")
user_pref("browser.toolbars.bookmarks.visibility", "always");

// Allow chrome/userChrome.css to load
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// --- Privacy & Telemetry ---
user_pref("privacy.trackingprotection.enabled", true);
user_pref("privacy.donottrackheader.enabled", true);
user_pref("toolkit.telemetry.enabled", false);
user_pref("toolkit.telemetry.unified", false);
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("app.shield.optoutstudies.enabled", false);

// --- Annoyances & Built-in Bloat ---
user_pref("extensions.pocket.enabled", false);
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
user_pref("browser.newtabpage.activity-stream.showSponsored", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
user_pref("signon.rememberSignons", false); // Disable built-in password prompt if using NordPass

// --- Linux / Wayland / Portal Integration ---
user_pref("widget.use-xdg-desktop-portal.file-picker", 1);
user_pref("media.ffmpeg.vaapi.enabled", true);
