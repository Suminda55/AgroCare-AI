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
        throw new Error("Unable to connect to AgroCare AI.");
    }

    let data;

    try {
        data = await response.json();
    } catch (_) {
        throw new Error("Invalid server response.");
    }

    if (!response.ok || data?.success !== true) {
        const message = data?.message;

        throw new Error(
            typeof message === "string" && message.length <= 200
                ? message
                : "Authentication request failed."
        );
    }

    return data;
}

function showMessage(message, type) {
    const messageBox = document.getElementById("message");

    messageBox.textContent = message;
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
                "Use 15 to 128 characters.",
                "error"
            );

            return;
        }

        if (password !== confirmation) {
            showMessage("Passwords do not match", "error");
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
                "Account created. You can now sign in.",
                "success"
            );

        } catch (error) {
            window.AgroCarePasswordUI?.resetForm(registerForm, true);
            showMessage(error.message, "error");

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
            showMessage("Enter a valid password.", "error");
            return;
        }

        setAuthBusy(loginForm, true);

        try {
            await authRequest("/api/login", {
                email: email,
                password: password
            });

            showMessage("Login successful.", "success");

            window.location.assign("dashboard.html");

        } catch (error) {
            window.AgroCarePasswordUI?.resetForm(loginForm, true);
            showMessage(error.message, "error");

            setAuthBusy(loginForm, false);
        }
    });
}
