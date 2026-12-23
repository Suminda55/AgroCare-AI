async function authRequest(endpoint, userData) {

    const response = await fetch(API_URL + endpoint, {

        method: "POST",

        headers: {
            "Content-Type": "application/json"
        },

        credentials: "same-origin",

        body: JSON.stringify(userData)

    });

    const data = await response.json();

    if (!response.ok) {

        throw new Error(data.message);

    }

    return data;
}
function showMessage(message, type) {

    const messageBox = document.getElementById("message");

    messageBox.textContent = message;

    messageBox.className = type;

}
const registerForm = document.getElementById("registerForm");

if (registerForm) {

    registerForm.addEventListener("submit", async function (event) {

        event.preventDefault();

        const fullName = document.getElementById("fullName").value;

        const email = document.getElementById("email").value;

        const password = document.getElementById("password").value;

        const confirmPassword =
            document.getElementById("confirmPassword").value;

        if (password !== confirmPassword) {

            showMessage("Passwords do not match", "error");

            return;

        }

        const button = registerForm.querySelector("button");
        button.disabled = true;

        try {

            const data = await authRequest("/api/register", {

                full_name: fullName,

                email: email,

                password: password

            });

            showMessage(data.message, "success");

            registerForm.reset();

        } catch (error) {

            showMessage(error.message, "error");

        } finally {

            button.disabled = false;

        }

    });

}
const loginForm = document.getElementById("loginForm");

if (loginForm) {

    loginForm.addEventListener("submit", async function (event) {

        event.preventDefault();

        const email = document.getElementById("email").value;

        const password = document.getElementById("password").value;

        const button = loginForm.querySelector("button");
        button.disabled = true;

        try {

            const data = await authRequest("/api/login", {

                email: email,

                password: password

            });

            showMessage(data.message, "success");

            loginForm.reset();

            window.location.assign("dashboard.html");

        } catch (error) {

            showMessage(error.message, "error");

        } finally {

            button.disabled = false;

        }

    });

}