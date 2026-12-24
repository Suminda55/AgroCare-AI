import unittest

from collections import Counter
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urlsplit


ROOT = Path(__file__).resolve().parent.parent / "frontend"

PAGES = (
    "index.html",
    "detect.html",
    "dashboard.html",
    "profile.html",
    "scan-report.html",
    "login.html",
    "register.html",
)


class PageParser(HTMLParser):

    def __init__(self):
        super().__init__()

        self.ids = Counter()
        self.inputs = {}
        self.buttons = []
        self.forms = {}
        self.nav_links = []
        self.nav_text = []
        self.assets = []
        self.scripts = []
        self.guides = []
        self.current_form = None
        self.in_nav = False

    def handle_starttag(self, tag, attributes):

        attrs = dict(attributes)

        if "id" in attrs:
            self.ids[attrs["id"]] += 1

        if tag == "nav":
            self.in_nav = True

        if tag == "a" and self.in_nav:
            self.nav_links.append(attrs)

        if tag == "input" and "id" in attrs:
            self.inputs[attrs["id"]] = attrs

        if tag == "form":
            self.current_form = attrs.get("id")
            self.forms[self.current_form] = attrs

        if tag == "button":
            self.buttons.append(
                (self.current_form, attrs)
            )

        if "data-password-guide" in attrs:
            self.guides.append(
                attrs["data-password-guide"]
            )

        if tag == "link" and attrs.get("rel") == "stylesheet":
            self.assets.append(attrs["href"])

        if tag == "script" and "src" in attrs:
            self.assets.append(attrs["src"])
            self.scripts.append(
                urlsplit(attrs["src"]).path
            )

    def handle_endtag(self, tag):

        if tag == "nav":
            self.in_nav = False

        if tag == "form":
            self.current_form = None

    def handle_data(self, data):

        if self.in_nav:
            self.nav_text.append(data)


def parse(page):

    parser = PageParser()

    parser.feed(
        (ROOT / page).read_text(encoding="utf-8")
    )

    parser.close()

    return parser


class FrontendContractTests(unittest.TestCase):

    def test_unique_document_ids(self):

        for page in PAGES:
            with self.subTest(page=page):

                document = parse(page)

                self.assertFalse([
                    key
                    for key, count in document.ids.items()
                    if count > 1
                ])


    def test_consistent_navigation(self):

        base = [
            "index.html",
            "detect.html",
            "dashboard.html",
            "profile.html"
        ]

        for page in PAGES:
            with self.subTest(page=page):

                document = parse(page)
                links = list(base)

                if page in (
                    "index.html",
                    "detect.html",
                    "login.html",
                    "register.html"
                ):
                    links.append("login.html")

                if page in (
                    "login.html",
                    "register.html"
                ):
                    links.append("register.html")

                actual = [
                    item.get("href")
                    for item in document.nav_links
                ]

                self.assertEqual(
                    actual,
                    ["index.html"] + links
                )

                for href in actual:
                    self.assertTrue(
                        (ROOT / href).is_file()
                    )


    def test_active_navigation_indicator(self):

        for page in PAGES:
            with self.subTest(page=page):

                active = [
                    item.get("href")
                    for item in parse(page).nav_links
                    if item.get("aria-current") == "page"
                ]

                expected = (
                    [] if page == "scan-report.html"
                    else [page]
                )

                self.assertEqual(active, expected)


    def test_no_literal_navigation_artifacts(self):

        for page in PAGES:
            with self.subTest(page=page):

                self.assertNotIn(
                    r"\n",
                    "".join(parse(page).nav_text)
                )


    def test_local_assets_exist(self):

        for page in PAGES:
            with self.subTest(page=page):

                for asset in parse(page).assets:

                    url = urlsplit(asset)

                    self.assertFalse(url.scheme)
                    self.assertFalse(url.netloc)

                    target = ROOT / url.path

                    self.assertTrue(
                        target.is_file(),
                        f"Missing asset: {asset}"
                    )


    def test_password_controls_and_autofill(self):

        cases = {
            "login.html": {
                "password": "current-password",
            },
            "register.html": {
                "password": "new-password",
                "confirmPassword": "new-password",
            },
            "profile.html": {
                "currentPassword": "current-password",
                "newPassword": "new-password",
                "confirmNewPassword": "new-password",
            },
        }

        for page, fields in cases.items():

            document = parse(page)

            for field_id, autocomplete in fields.items():

                with self.subTest(
                    page=page,
                    field=field_id
                ):

                    field = document.inputs[field_id]

                    self.assertEqual(
                        field.get("type"),
                        "password"
                    )

                    self.assertEqual(
                        field.get("autocomplete"),
                        autocomplete
                    )

                    self.assertTrue(field.get("name"))

                    toggles = [
                        button
                        for _, button in document.buttons
                        if button.get("data-password-toggle")
                        == field_id
                    ]

                    self.assertEqual(len(toggles), 1)

                    button = toggles[0]

                    self.assertEqual(
                        button.get("type"),
                        "button"
                    )

                    self.assertEqual(
                        button.get("aria-controls"),
                        field_id
                    )

                    self.assertEqual(
                        button.get("aria-pressed"),
                        "false"
                    )


    def test_password_form_and_script_integration(self):

        cases = (
            (
                "login.html",
                "loginForm",
                "js/auth.js",
                None
            ),
            (
                "register.html",
                "registerForm",
                "js/auth.js",
                "password"
            ),
            (
                "profile.html",
                "passwordChangeForm",
                "js/profile.js",
                "newPassword"
            ),
        )

        for page, form_id, controller, guide in cases:

            with self.subTest(page=page):

                document = parse(page)

                self.assertEqual(
                    document.forms[form_id].get("method"),
                    "post"
                )

                submit_buttons = [
                    button
                    for parent, button in document.buttons
                    if parent == form_id
                    and button.get("type") == "submit"
                ]

                self.assertEqual(
                    len(submit_buttons),
                    1
                )

                self.assertLess(
                    document.scripts.index("js/password-ui.js"),
                    document.scripts.index(controller)
                )

                if guide is not None:
                    self.assertIn(
                        guide,
                        document.guides
                    )


if __name__ == "__main__":
    unittest.main(verbosity=2)
