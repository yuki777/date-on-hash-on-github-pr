# Date on Hash on GitHub PR

Show the committer date beside commit hashes on GitHub pull requests in pale yellow labels, and an icon for each commit's CI status: running, failed, or passed.

![Before and after: commit dates and CI status icons after GitHub's commit time in pull request commit rows](https://github.com/yuki777/date-on-hash-on-github-pr/raw/a25ed2d1bb3a7b84d08b9aaa1aa4272815a8f827/images/before-after.png)

## Chrome Web Store

[Install from the Chrome Web Store](https://chromewebstore.google.com/detail/date-on-hash-on-github-pr/filhglmdegdbgclfohfboelbdkggfngc).

After installation, open or reload a GitHub pull request to see dates beside matching commit hashes.

Extension ID: `filhglmdegdbgclfohfboelbdkggfngc`.

You can also load the extension locally using the instructions below.

## Date labels

Labels show the commit's local timestamp, such as `Oct 27, 11:33`. GitHub already shows the relative time, such as `2m ago`, in the commit row, so the label does not repeat it.

Months use English abbreviations, days have no leading zero, and hours and minutes use two digits in 24-hour time. The label omits the year, seconds, and UTC offset. Hover over it to see the original ISO timestamp. Timestamps follow your browser's local time zone.

## CI status icon

An icon after the date label shows the commit's CI status:

- Red x: at least one check failed. Failed states are `failure`, `error`, `startup failure`, `timed out`, and `cancelled`. A failure is shown even while other checks are still running.
- Yellow dot: no check has failed and at least one is still queued or running.
- Green check: every check finished and at least one passed.

Click the icon to open the first check in that state, such as the failed GitHub Actions job, in a new tab. Hover over it to see the check names and states. Commits with no checks, or only skipped checks, show no icon.

While a commit still has running checks, or has no checks yet and was committed less than an hour ago, its status is fetched again once per minute while the tab is visible. The icon switches from the yellow dot to the result when the checks finish. A finished status is not fetched again until the page is reloaded, even if a check is re-run.

## Load the extension locally

Clone this repository or download and extract its ZIP:

```sh
git clone https://github.com/yuki777/date-on-hash-on-github-pr.git
```

1. Open `chrome://extensions` in Chrome.
2. Enable **Developer mode**.
3. Click **Load unpacked**.
4. Select the repository folder that contains `manifest.json`.
5. Reload any GitHub pull request that was already open.

No build, extension account, or GitHub token setup is required. There is no settings page.

## Supported pages

The extension adds labels on `https://github.com/OWNER/REPO/pull/NUMBER` and its subpages. It supports matching commit hash links in Conversation, Commits, and Files views, including links added after the page loads. It also supports the commit rows of the new PR Overview page (`?overview=true`), whose hashes link to `/pull/NUMBER/changes/SHA`. In those commit rows, the label and icon sit right after GitHub's own commit time, such as `· 21m ago` or `· Oct 17`, next to the commit message. A row without that time, and every other hash link, keeps them beside the hash.

The content script is registered for all of `github.com` so it can handle navigation from a non-PR page into a PR without a full page reload. It checks the current URL and adds labels only on PR pages. GitHub Enterprise Server on other domains is not supported.

## Data handling

The extension reads GitHub URLs and page HTML in your browser to find commit hashes and `committedDate` values. If the current page lacks a date, it fetches the PR's commit list and, if necessary, an individual commit page from the same GitHub repository. It uses the committer date, not the author date or push time.

For each commit hash, it also fetches the JSON check summary that GitHub's own commit page uses (`/OWNER/REPO/commit/SHA/status-details`). It reads check names, states, and detail links from it.

It fetches the full HTML before selecting the needed date, so the received page may include usernames, commit messages, or code. Page information is not sent to a developer backend or analytics service. Requests use the browser's normal GitHub login state; the extension does not independently read or store cookie values, passwords, or access tokens.

The extension keeps its processing cache in tab memory. The cache can survive navigation within GitHub and is discarded on a full page reload or when the page closes. It does not use extension-specific persistent storage or the browsing history API.

Requests are limited to three at a time and time out after 15 seconds. If a date or check status cannot be retrieved, no label or icon is shown. Reload the page to retry.

## Releasing

Releases are automated with [tagpr](https://github.com/Songmu/tagpr) (`.tagpr`, `.github/workflows/tagpr.yml`).

1. Each push to `main` creates or updates a release pull request that bumps `version` in `manifest.json` (patch by default) and updates `CHANGELOG.md`. Add the `tagpr:minor` or `tagpr:major` label to the release pull request, or edit the version in it, to choose a bigger bump.
2. Merging the release pull request tags `vX.Y.Z` and creates a GitHub Release.
3. The same workflow builds `date-on-hash-on-github-pr-X.Y.Z.zip` with `scripts/package.sh` and attaches it to the release.
4. If the Chrome Web Store secrets are set, the workflow also uploads the zip to the store and submits it for review. Otherwise it skips this step, and the zip from the release can be uploaded in the Developer Dashboard.

Repository settings needed:

- **Settings > Actions > General > Workflow permissions**: enable **Allow GitHub Actions to create and approve pull requests**.
- **Settings > Secrets and variables > Actions** (optional, for the store upload): `CWS_PUBLISHER_ID`, `CWS_CLIENT_ID`, `CWS_CLIENT_SECRET`, and `CWS_REFRESH_TOKEN`, created as described in [Use the Chrome Web Store API](https://developer.chrome.com/docs/webstore/using-api).

To build the zip locally, run `./scripts/package.sh`. The zip is written to `dist/`.

## Privacy policy

Read the [published privacy policy](https://yuki777.github.io/date-on-hash-on-github-pr/) or its [Markdown source](docs/privacy-policy.md).

## Verification and limitations

Earlier builds were loaded in Chromium and checked against two public PRs in Conversation, Commits, and Files views. Browser checks covered dynamic links, navigation, duplicate prevention, and failed retrieval. The extracted 1.0.7 submission package was checked for the exact compact format, minute/hour/day boundaries, automatic updates, preserved ISO timestamps, and three local time zones. Public PR screenshots were recaptured with the compact labels.

The CI status icon was checked against mocked GitHub responses; it relies on an undocumented GitHub endpoint. Private repositories and very large PRs have not been tested. GitHub HTML or embedded data changes may require an extension update.

This Manifest V3 extension uses [content scripts](https://developer.chrome.com/docs/extensions/develop/concepts/content-scripts) and [same-origin requests](https://developer.chrome.com/docs/extensions/develop/concepts/network-requests). It requests GitHub site access without additional extension API permissions. It has no external runtime libraries or background service worker.
