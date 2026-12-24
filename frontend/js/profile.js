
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

    element.textContent = message;

    element.dataset.error = String(isError);
}


function requireLogin(message) {

    csrfToken = null;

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
    statusElement.textContent = message;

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

        requireLogin(
            "Your session has expired. Please log in again."
        );

        throw new Error("Login required.");
    }

    if (!response.ok || data.success !== true) {

        const message = data.message;

        const error = new Error(
            typeof message === "string" && message.length <= 200
                ? message
                : "Unable to complete request."
        );

        error.statusCode = response.status;

        throw error;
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

    document.getElementById(
        "profileCreatedAt"
    ).textContent =
        user.created_at && !Number.isNaN(date.getTime())
            ? `Member since ${date.toLocaleDateString("en-LK")}`
            : "";
}


async function loadProfile() {

    try {

        const data = await profileRequest("/api/profile");

        if (
            !data.user ||
            typeof data.csrf_token !== "string" ||
            data.csrf_token.length !== 43
        ) {

            throw new Error("Invalid profile response.");
        }

        csrfToken = data.csrf_token;

        displayProfile(data.user);

        statusElement.hidden = true;

        loginLink.hidden = true;

        content.hidden = false;

    } catch (error) {

        statusElement.hidden = false;

        statusElement.textContent = error.message;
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
            data.message
        );

    } catch (error) {

        showMessage(
            "profileEditMessage",
            error.message,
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
                "Enter your current password.",
                true
            );

            return;
        }

        if (nextLength < 15 || nextLength > 128) {
            showMessage(
                "passwordChangeMessage",
                "Use 15 to 128 characters.",
                true
            );

            return;
        }

        if (current === next) {
            showMessage(
                "passwordChangeMessage",
                "Choose a different new password.",
                true
            );

            return;
        }

        if (next !== confirmation) {

            showMessage(
                "passwordChangeMessage",
                "New passwords do not match.",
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
                    "Password change could not be confirmed. "
                    + "Please log in again."
                );

                return;
            }

            requireLogin(
                "Password changed successfully. Please log in again."
            );

        } catch (error) {

            if (!content.hidden) {
                if (
                    error.statusCode === 400 ||
                    error.statusCode === 403
                ) {
                    showMessage(
                        "passwordChangeMessage",
                        error.message,
                        true
                    );
                } else {
                    requireLogin(
                        "Password change could not be confirmed. "
                        + "Please log in again before retrying."
                    );
                }
            }

        } finally {

            passwordForm.reset();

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

            requireLogin("You have been logged out.");

        } catch (error) {

            statusElement.hidden = false;

            statusElement.textContent = error.message;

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
    statusElement.textContent = "Verifying session...";

    loginLink.hidden = true;

    setBusy(false);

    loadProfile();
});

loadProfile();
