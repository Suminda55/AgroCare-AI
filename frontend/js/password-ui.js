(function () {
    "use strict";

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

        button.textContent = visible ? "Hide" : "Show";

        button.setAttribute(
            "aria-pressed",
            String(visible)
        );

        const label = button.dataset.passwordLabel || "password";

        button.setAttribute(
            "aria-label",
            `${visible ? "Hide" : "Show"} ${label}`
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
            status.textContent = "Maximum length is 128 characters.";
        } else if (valid) {
            status.textContent =
                `${length} characters - length requirement met`;
        } else {
            status.textContent =
                `${length} / 15 minimum characters`;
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

    window.AgroCarePasswordUI = Object.freeze({
        resetForm
    });
})();
