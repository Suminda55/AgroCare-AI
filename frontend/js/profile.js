
"use strict";

let csrfToken = null;

let busy = false;

const content = document.getElementById("profileContent");

const statusElement =
    document.getElementById("profileStatus");

const loginLink =
    document.getElementById("profileLoginLink");

const editForm =
    document.getElementById("profileEditForm");

const passwordForm =
    document.getElementById("passwordChangeForm");

const logoutButton =
    document.getElementById("profileLogoutButton");

const profileMessages = new Map();
const validityMessages = new WeakMap();
let profileCreatedDate = null;

function pt(key, values = {}) {
    return window.AgroCareI18n.t("profile." + key, values);
}

function profileLocale() {
    return {en:"en-LK", si:"si-LK", ta:"ta-LK"}[
        window.AgroCareI18n.language
    ] || "en-LK";
}

function localizedText(element, key, values = {}) {
    element.removeAttribute("data-i18n");
    if (key) {
        profileMessages.set(element, {key, values});
        element.textContent = pt(key, values);
    } else {
        profileMessages.delete(element);
        element.textContent = "";
    }
}

function renderMemberSince() {
    const element = document.getElementById("profileCreatedAt");
    element.textContent = profileCreatedDate
        ? pt("member_since", {date: profileCreatedDate.toLocaleDateString(profileLocale())})
        : "";
}

class ProfileUiError extends Error {
    constructor(key, statusCode = null) {
        super(key);
        this.key = key;
        this.statusCode = statusCode;
    }
}

function profileErrorKey(error, fallback = "request_failed") {
    return error instanceof ProfileUiError ? error.key : fallback;
}

const profileServerErrors = new Map([
    ["Unable to load profile", "load_failed"],
    ["Unable to update profile", "update_failed"],
    ["Unable to change password", "password_failed"],
    ["Invalid security token. Reload the profile.", "security_token"],
    ["Only full name updates are supported.", "only_name"],
    ["Full name must be text.", "name_invalid"],
    ["Full name must contain 1 to 100 characters.", "name_length"],
    ["Full name contains invalid characters.", "name_invalid"],
    ["Invalid password change request.", "invalid_password_request"],
    ["Invalid current password.", "enter_current"],
    ["Invalid new password.", "length"],
    ["Current password is incorrect.", "current_incorrect"],
    ["New password must contain 15 to 128 characters.", "length"],
    ["Choose a password different from your current password.", "different"]
]);

function clearProfileValidity() {
    for (const field of [editForm, passwordForm].flatMap(
        form => Array.from(form.querySelectorAll("input"))
    )) {
        validityMessages.delete(field);
        field.setCustomValidity("");
    }
}

function refreshProfileLanguage() {
    for (const [element, message] of profileMessages) {
        element.textContent = pt(message.key, message.values);
    }

    // Translate date and messages only: never refill name or password inputs.
    renderMemberSince();

    for (const field of [editForm, passwordForm].flatMap(
        form => Array.from(form.querySelectorAll("input"))
    )) {
        const key = validityMessages.get(field);
        if (key) field.setCustomValidity(pt(key));
    }
}

for (const field of [editForm, passwordForm].flatMap(
    form => Array.from(form.querySelectorAll("input"))
)) {
    field.addEventListener("invalid", () => {
        const key = field.validity.valueMissing ? "required" : "invalid_field";
        validityMessages.set(field, key);
        field.setCustomValidity(pt(key));
    });
    field.addEventListener("input", () => {
        validityMessages.delete(field);
        field.setCustomValidity("");
    });
}
window.addEventListener("agrocare:languagechange", refreshProfileLanguage);



function setBusy(value) {

    busy = value;

    content.setAttribute("aria-busy", String(value));

    if (value) {
        window.AgroCarePasswordUI?.resetForm(passwordForm);
    }

    for (const input of passwordForm.querySelectorAll("input")) {
        input.readOnly = value;
    }

    document.getElementById("profileFullName").readOnly = value;

    for (const button of content.querySelectorAll("button")) {

        button.disabled = value;
    }
}


function showMessage(id, message, isError = false) {

    const element = document.getElementById(id);

    localizedText(element, message);

    element.dataset.error = String(isError);
}


function requireLogin(message) {

    csrfToken = null;
    profileCreatedDate = null;
    clearProfileValidity();
    localizedText(document.getElementById("profileEditMessage"), "");
    localizedText(document.getElementById("passwordChangeMessage"), "");

    passwordForm.reset();

    window.AgroCarePasswordUI?.resetForm(
        passwordForm,
        true
    );

    for (const id of [
        "profileDisplayName",
        "profileEmailText",
        "profileCreatedAt",
        "profileAvatar"
    ]) {
        document.getElementById(id).textContent = "";
    }

    document.getElementById("profileFullName").value = "";
    document.getElementById("profileEmail").value = "";

    content.hidden = true;

    statusElement.hidden = false;
    localizedText(statusElement, message);

    loginLink.hidden = false;
}


async function profileRequest(endpoint, method = "GET", payload) {

    const headers = {
        "Accept": "application/json"
    };

    const options = {
        method,
        credentials: "same-origin",
        cache: "no-store",
        redirect: "error",
        headers
    };

    if (method !== "GET" && csrfToken) {

        headers["X-CSRF-Token"] = csrfToken;
    }

    if (payload !== undefined) {

        headers["Content-Type"] = "application/json";

        options.body = JSON.stringify(payload);
    }

    const response = await fetch(endpoint, options);

    const data = await response.json().catch(() => ({}));

    if (
        response.status === 401 ||
        (
            (endpoint === "/api/profile" ||
             endpoint === "/api/profile/password") &&
            response.status === 404
        ) ||
        (
            endpoint === "/api/profile/password" &&
            response.status === 409
        )
    ) {

        requireLogin("session_expired");

        throw new ProfileUiError("session_expired", response.status);
    }

    if (!response.ok || data.success !== true) {

        const key = profileServerErrors.get(data.message) || "request_failed";

        throw new ProfileUiError(key, response.status);
    }

    return data;
}


function displayProfile(user) {

    document.getElementById(
        "profileDisplayName"
    ).textContent = user.full_name;

    document.getElementById(
        "profileEmailText"
    ).textContent = user.email;

    document.getElementById(
        "profileFullName"
    ).value = user.full_name;

    document.getElementById(
        "profileEmail"
    ).value = user.email;

    document.getElementById(
        "profileAvatar"
    ).textContent = (
        Array.from(user.full_name.trim())[0] || "U"
    ).toUpperCase();

    const date = new Date(user.created_at);

    profileCreatedDate = user.created_at && !Number.isNaN(date.getTime())
        ? date : null;

    renderMemberSince();
}


async function loadProfile() {

    try {

        const data = await profileRequest("/api/profile");

        if (
            !data.user ||
            typeof data.csrf_token !== "string" ||
            data.csrf_token.length !== 43
        ) {

            throw new ProfileUiError("invalid_response");
        }

        csrfToken = data.csrf_token;

        displayProfile(data.user);

        localizedText(statusElement, "");
        statusElement.hidden = true;

        loginLink.hidden = true;

        content.hidden = false;

    } catch (error) {

        statusElement.hidden = false;
        localizedText(statusElement, profileErrorKey(error, "load_failed"));
    }
}


editForm.addEventListener("submit", async function (event) {

    event.preventDefault();

    if (busy) {
        return;
    }

    setBusy(true);

    try {

        const data = await profileRequest(
            "/api/profile",
            "PATCH",
            {
                full_name: document.getElementById(
                    "profileFullName"
                ).value
            }
        );

        displayProfile(data.user);

        showMessage(
            "profileEditMessage",
            "saved"
        );

    } catch (error) {

        showMessage(
            "profileEditMessage",
            profileErrorKey(error, "update_failed"),
            true
        );

    } finally {

        setBusy(false);
    }
});


passwordForm.addEventListener(
    "submit",
    async function (event) {

        event.preventDefault();

        if (busy) {
            return;
        }

        const current = document.getElementById(
            "currentPassword"
        ).value;

        const next = document.getElementById(
            "newPassword"
        ).value;

        const confirmation = document.getElementById(
            "confirmNewPassword"
        ).value;

        const currentLength = Array.from(current).length;
        const nextLength = Array.from(next).length;

        if (currentLength === 0 || currentLength > 128) {
            showMessage(
                "passwordChangeMessage",
                "enter_current",
                true
            );

            return;
        }

        if (nextLength < 15 || nextLength > 128) {
            showMessage(
                "passwordChangeMessage",
                "length",
                true
            );

            return;
        }

        if (current === next) {
            showMessage(
                "passwordChangeMessage",
                "different",
                true
            );

            return;
        }

        if (next !== confirmation) {

            showMessage(
                "passwordChangeMessage",
                "mismatch",
                true
            );

            return;
        }

        setBusy(true);

        try {

            const data = await profileRequest(
                "/api/profile/password",
                "POST",
                {
                    current_password: current,
                    new_password: next
                }
            );

            if (data.reauthentication_required !== true) {
                requireLogin(
                    "unconfirmed"
                );

                return;
            }

            requireLogin(
                "password_changed"
            );

        } catch (error) {

            if (!content.hidden) {
                if (
                    error.statusCode === 400 ||
                    error.statusCode === 403
                ) {
                    showMessage(
                        "passwordChangeMessage",
                        profileErrorKey(error, "password_failed"),
                        true
                    );
                } else {
                    requireLogin(
                        "unconfirmed_retry"
                    );
                }
            }

        } finally {

            passwordForm.reset();
            clearProfileValidity();

            window.AgroCarePasswordUI?.resetForm(
                passwordForm,
                true
            );

            setBusy(false);
        }
    }
);


logoutButton.addEventListener(
    "click",
    async function () {

        if (busy) {
            return;
        }

        setBusy(true);

        try {

            await profileRequest(
                "/api/logout",
                "POST"
            );

            requireLogin("logged_out");

        } catch (error) {

            statusElement.hidden = false;

            localizedText(statusElement, profileErrorKey(error));

        } finally {

            setBusy(false);
        }
    }
);


window.addEventListener("pagehide", () => {
    window.AgroCarePasswordUI?.resetForm(
        passwordForm,
        true
    );
});

window.addEventListener("pageshow", (event) => {
    if (!event.persisted) {
        return;
    }

    csrfToken = null;

    content.hidden = true;

    statusElement.hidden = false;
    localizedText(statusElement, "verifying");

    loginLink.hidden = true;

    setBusy(false);

    loadProfile();
});

localizedText(statusElement, "loading");
loadProfile();
