(() => {
    "use strict";

    let catalog = null;
    const ui = window.AgroCareI18n;
    const nativeLanguage = () => ["si", "ta"].includes(ui.language);

    function entry(className) {
        if (!nativeLanguage() || typeof className !== "string" || !catalog) return null;
        if (!Object.prototype.hasOwnProperty.call(catalog.classes, className)) return null;
        return catalog.classes[className][ui.language] || null;
    }

    function label(className, fallback) {
        const item = entry(className);
        return item ? `${item.crop} - ${item.display_name}` : fallback;
    }

    function recommendation(original) {
        const localized = entry(original.class_name);
        if (!localized) return original;
        const common = catalog.common[ui.language];
        // Keep the canonical class, priority, sources and status from the API.
        return {
            ...original,
            crop: localized.crop,
            display_name: localized.display_name,
            symptoms: localized.symptoms,
            management: localized.management,
            prevention: localized.prevention,
            management_heading: common.management_heading,
            disclaimer: common.disclaimer,
            chemical_guidance: common.chemical_guidance,
            local_guidance: {
                ...original.local_guidance,
                text: common.local_guidance
            }
        };
    }

    function priority(value) {
        if (["routine_monitoring", "consult_if_suspected", "prompt_expert_review"].includes(value)) {
            return ui.t("disease.priority_" + value);
        }
        return ui.t("disease.advice");
    }

    function notice(missing) {
        const node = document.getElementById("diseaseTranslationNotice");
        if (!node) return;
        node.hidden = !(nativeLanguage() && missing);
        node.textContent = node.hidden ? "" : ui.t("disease.translation_unavailable");
    }

    function locale() {
        return {en: "en-LK", si: "si-LK", ta: "ta-LK"}[ui.language] || "en-LK";
    }

    function sources(id, items) {
        const list = document.getElementById(id);
        list.replaceChildren();
        for (const source of items || []) {
            try {
                const url = new URL(source.url);
                if (url.protocol !== "https:") continue;
                const li = document.createElement("li");
                const link = document.createElement("a");
                link.href = url.href;
                link.textContent = source.title;
                link.target = "_blank";
                link.rel = "noopener noreferrer";
                li.appendChild(link);
                list.appendChild(li);
            } catch {
                continue;
            }
        }
    }

    function fill(id, items) {
        const list = document.getElementById(id);
        list.replaceChildren();
        if (!Array.isArray(items)) return;
        for (const item of items) {
            if (typeof item !== "string") continue;
            const li = document.createElement("li");
            li.textContent = item;
            list.appendChild(li);
        }
    }

    window.AgroCareDiseaseI18n = Object.freeze({
        entry, label, recommendation, priority, notice, locale, sources, fill,
        t: (key, values = {}) => ui.t(key, values)
    });

    fetch("/api/localization/diseases", {
        credentials: "same-origin",
        cache: "no-store",
        headers: {"Accept": "application/json"}
    }).then(response => {
        if (!response.ok) throw new Error("Translation catalog unavailable");
        return response.json();
    }).then(data => {
        if (data.schema_version !== 1 ||
            data.source_sha256 !== "de7bcf2d103aa17e5066ab657145dfbf45f71dee68de84f42b88c4f5e9b37c2b" ||
            !data.classes || Object.keys(data.classes).length !== 38 ||
            !data.common?.si || !data.common?.ta) {
            throw new Error("Invalid translation catalog");
        }
        catalog = data;
    }).catch(() => {
        catalog = null;
    }).finally(() => {
        window.dispatchEvent(new CustomEvent("agrocare:diseasecatalogready"));
    });
})();
