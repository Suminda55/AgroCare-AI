class AuthUiError extends Error {
    constructor(key) {
        super(key);
        this.key = key;
    }
}

function authErrorKey(message, status) {
    if (status === 413) return "auth.request_too_large";
    if (status === 429) return "auth.too_many_requests";
    if (status === 503) return "auth.unavailable";

    const messages = new Map([
        ["Invalid request", "auth.invalid_input"],
        ["Invalid input", "auth.invalid_input"],
        ["Invalid email address", "auth.invalid_email"],
        ["All fields are required", "auth.required"],
        ["Name or email is too long", "auth.too_long"],
        ["Password must contain 15 to 128 characters",
            "auth.password_policy"],
        ["Email already registered", "auth.email_registered"],
        ["Unable to register user", "auth.register_failed"],
        ["Invalid email or password", "auth.invalid_credentials"]
    ]);

    return messages.get(message) || "auth.failed";
}

let currentAuthMessage = null;

async function authRequest(endpoint, userData) {
    let response;

    try {
        response = await fetch(API_URL + endpoint, {
            method: "POST",

            headers: {
                "Content-Type": "application/json"
            },

            credentials: "same-origin",
            cache: "no-store",
            redirect: "error",
            body: JSON.stringify(userData)
        });
    } catch (_) {
        throw new AuthUiError("auth.connection_failed");
    }

    let data;

    try {
        data = await response.json();
    } catch (_) {
        throw new AuthUiError("auth.invalid_response");
    }

    if (!response.ok || data?.success !== true) {
        throw new AuthUiError(
            authErrorKey(data?.message, response.status)
        );
    }

    return data;
}

function showMessage(key, type) {
    currentAuthMessage = { key, type };

    const messageBox = document.getElementById("message");

    messageBox.textContent = window.AgroCareI18n.t(key);
    messageBox.className = type;
}

function setAuthBusy(form, busy) {
    form.dataset.busy = String(busy);
    form.setAttribute("aria-busy", String(busy));

    if (busy) {
        window.AgroCarePasswordUI?.resetForm(form);
    }

    for (const button of form.querySelectorAll("button")) {
        button.disabled = busy;
    }

    for (const input of form.querySelectorAll("input")) {
        input.readOnly = busy;
    }
}

const registerForm = document.getElementById("registerForm");

if (registerForm) {
    registerForm.addEventListener("submit", async (event) => {
        event.preventDefault();

        if (registerForm.dataset.busy === "true") {
            return;
        }

        const fullName = document.getElementById("fullName").value;
        const email = document.getElementById("email").value;
        const password = document.getElementById("password").value;
        const confirmation =
            document.getElementById("confirmPassword").value;

        const length = Array.from(password).length;

        if (length < 15 || length > 128) {
            showMessage(
                "auth.password_policy",
                "error"
            );

            return;
        }

        if (password !== confirmation) {
            showMessage("auth.password_mismatch", "error");
            return;
        }

        setAuthBusy(registerForm, true);

        try {
            await authRequest("/api/register", {
                full_name: fullName,
                email: email,
                password: password
            });

            registerForm.reset();

            window.AgroCarePasswordUI?.resetForm(registerForm);

            showMessage(
                "auth.created",
                "success"
            );

        } catch (error) {
            window.AgroCarePasswordUI?.resetForm(registerForm, true);
            showMessage(
                error instanceof AuthUiError
                    ? error.key
                    : "auth.failed",
                "error"
            );

        } finally {
            setAuthBusy(registerForm, false);
        }
    });
}

const loginForm = document.getElementById("loginForm");

if (loginForm) {
    loginForm.addEventListener("submit", async (event) => {
        event.preventDefault();

        if (loginForm.dataset.busy === "true") {
            return;
        }

        const email = document.getElementById("email").value;
        const password = document.getElementById("password").value;
        const length = Array.from(password).length;

        if (length === 0 || length > 128) {
            showMessage("auth.valid_password", "error");
            return;
        }

        setAuthBusy(loginForm, true);

        try {
            await authRequest("/api/login", {
                email: email,
                password: password
            });

            showMessage("auth.login_success", "success");

            window.location.assign("dashboard.html");

        } catch (error) {
            window.AgroCarePasswordUI?.resetForm(loginForm, true);
            showMessage(
                error instanceof AuthUiError
                    ? error.key
                    : "auth.failed",
                "error"
            );

            setAuthBusy(loginForm, false);
        }
    });
}


for (const form of [registerForm, loginForm]) {
    if (!form) continue;

    form.addEventListener("invalid", event => {
        const input = event.target;

        if (!(input instanceof HTMLInputElement)) return;

        input.setCustomValidity("");

        if (input.validity.valueMissing) {
            input.setCustomValidity(
                window.AgroCareI18n.t("auth.required")
            );
        } else if (input.validity.typeMismatch) {
            input.setCustomValidity(
                window.AgroCareI18n.t("auth.invalid_email")
            );
        } else if (!input.validity.valid) {
            input.setCustomValidity(
                window.AgroCareI18n.t("auth.invalid_input")
            );
        }
    }, true);

    form.addEventListener("input", event => {
        if (event.target instanceof HTMLInputElement) {
            event.target.setCustomValidity("");
        }
    });
}

window.addEventListener("agrocare:languagechange", () => {
    if (currentAuthMessage) {
        showMessage(
            currentAuthMessage.key,
            currentAuthMessage.type
        );
    }

    for (const form of [registerForm, loginForm]) {
        if (!form) continue;

        for (const input of form.querySelectorAll("input")) {
            input.setCustomValidity("");
        }
    }
});
