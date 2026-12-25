(function () {
    "use strict";

    function t(key, values = {}) {
        return window.AgroCareI18n.t(key, values);
    }

    const fieldLabels = new Map([
        ["password", "auth.password"],
        ["confirm password", "auth.confirm_password"],
        ["current password", "password.current"],
        ["new password", "password.new"],
        ["confirm new password", "password.confirm_new"]
    ]);

    function getInput(button) {
        const input = document.getElementById(
            button.dataset.passwordToggle
        );

        return input instanceof HTMLInputElement
            ? input
            : null;
    }

    function setVisibility(button, input, visible) {
        input.type = visible ? "text" : "password";

        button.textContent = t(visible ? "password.hide" : "password.show");

        button.setAttribute(
            "aria-pressed",
            String(visible)
        );

        const label = button.dataset.passwordLabel || "password";

        const field = t(
            fieldLabels.get(label) || "auth.password"
        );

        button.setAttribute(
            "aria-label",
            t(
                visible
                    ? "password.hide_field"
                    : "password.show_field",
                { field }
            )
        );
    }

    function updateGuide(guide) {
        const input = document.getElementById(
            guide.dataset.passwordGuide
        );

        const status = guide.querySelector(".password-length");

        if (!input || !status) {
            return;
        }

        const length = Array.from(input.value).length;
        const valid = length >= 15 && length <= 128;

        status.classList.toggle("valid", valid);
        status.classList.toggle("invalid", length > 128);

        if (length > 128) {
            status.textContent = t("password.maximum");
        } else if (valid) {
            status.textContent =
                t("password.valid", { length });
        } else {
            status.textContent =
                t("password.minimum", { length });
        }
    }

    function resetForm(form, clearPasswords = false) {
        for (const button of form.querySelectorAll(
            "[data-password-toggle]"
        )) {
            const input = getInput(button);

            if (!input) {
                continue;
            }

            setVisibility(button, input, false);

            if (clearPasswords) {
                input.value = "";
            }
        }

        for (const guide of form.querySelectorAll(
            "[data-password-guide]"
        )) {
            updateGuide(guide);
        }
    }

    for (const button of document.querySelectorAll(
        "[data-password-toggle]"
    )) {
        const input = getInput(button);

        if (!input) {
            continue;
        }

        button.addEventListener("click", () => {
            if (button.disabled || input.disabled || input.readOnly) {
                return;
            }

            setVisibility(
                button,
                input,
                input.type === "password"
            );
        });
    }

    for (const guide of document.querySelectorAll(
        "[data-password-guide]"
    )) {
        const input = document.getElementById(
            guide.dataset.passwordGuide
        );

        if (!input) {
            continue;
        }

        input.addEventListener("input", () => updateGuide(guide));

        input.addEventListener("change", () => updateGuide(guide));

        updateGuide(guide);
    }

    function refreshLanguage() {
        for (const button of document.querySelectorAll(
            "[data-password-toggle]"
        )) {
            const input = getInput(button);

            if (input) {
                setVisibility(
                    button,
                    input,
                    input.type === "text"
                );
            }
        }

        for (const guide of document.querySelectorAll(
            "[data-password-guide]"
        )) {
            updateGuide(guide);
        }
    }

    window.addEventListener(
        "agrocare:languagechange",
        refreshLanguage
    );

    refreshLanguage();

    window.AgroCarePasswordUI = Object.freeze({
        resetForm
    });
})();
