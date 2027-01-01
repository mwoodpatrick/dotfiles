---
type: Concept
description: ""
---

# Google Cloud AI

In Google Cloud, API keys are not generated directly inside a billing account; instead, you generate an API key inside a **Google Cloud Project** that is linked to your **Google Cloud Prepay** billing account.

Depending on whether you are using the **Gemini API (Google AI Studio)** or **standard Google Cloud APIs** (Maps, Cloud Translation, etc.), follow the matching path below:

---

### Option 1: For the Gemini API (via Google AI Studio)

If you set up Google Cloud Prepay to use Gemini models (such as through Google AI Studio or a Google AI Pro credit):

1. Open **[Google AI Studio](https://aistudio.google.com/)** and sign in with your Google account.
2. In the left-hand navigation menu, select **API keys** (or **Dashboard → API keys**).
3. Check the project list to see if your Prepay-linked project already has a default key:
* **If a key is listed:** Click **Copy** next to the key under that project.
* **If you need a new key:** Click **Create API key**, choose your existing Prepay-linked Google Cloud project from the dropdown (or create a new project and link your Prepay billing account on the AI Studio **Billing** page), and copy the generated key.



---

### Option 2: For Standard Google Cloud APIs (via Google Cloud Console)

If you are calling general Google Cloud services (such as Maps, Places, Vision, or YouTube APIs):

1. **Verify Your Project Is Linked to Your Prepay Billing Account:**
* Open the **[Google Cloud Console](https://console.cloud.google.com/)** and select your project from the top project picker.
* Open the navigation menu (**☰**) → **Billing**.
* Confirm that your **Prepay** billing account is listed as active for that project (if not, go to **My projects**, click the three-dot menu **⋮** next to your project → **Change billing**, and select your Prepay billing account).


2. **Enable the Specific API:**
* Go to **☰ → APIs & Services → Library**.
* Search for the API you plan to use and click **Enable**.


3. **Create the API Key:**
* Go to **☰ → APIs & Services → Credentials**.
* Click **+ Create credentials** at the top and select **API key**.
* Configure **API restrictions** (select the specific APIs this key is allowed to call) and **Application restrictions** (such as IP addresses or HTTP referrers) to protect your Prepay balance from unauthorized use.
* Click **Create** and copy the key string immediately.



*(Tip: Store the key in an environment variable such as `GEMINI_API_KEY` or `GOOGLE_API_KEY` rather than committing it directly into source code, and remember that with a Prepay account, API requests will stop immediately if your credit balance reaches `$0` until you add more credits).*
