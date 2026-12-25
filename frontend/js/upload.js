"use strict";

const D = window.AgroCareDiseaseI18n;
const {t} = D;
const byId = id => document.getElementById(id);
const input = byId("plantImage");
const preview = byId("preview");
const button = byId("detectButton");
const choose = byId("choosePlantImage");
const result = byId("result");
const predictionCard = byId("predictionCard");
const recommendationCard = byId("recommendationCard");
const unavailable = byId("recommendationUnavailable");
const MAX_FILE_SIZE = 10 * 1024 * 1024;
let imageURL = null;
let lastResult = null;
let messageKey = "";
let busy = false;

function setText(id, value) {
    byId(id).textContent = value ?? "";
}

function showMessage(key) {
    messageKey = key;
    result.textContent = key ? t(key) : "";
}

function renderFile() {
    const node = byId("plantImageName");
    node.removeAttribute("data-i18n");
    node.textContent = input.files[0]?.name || t("detect.no_file");
    preview.alt = t("detect.preview");
}

function clearCards() {
    predictionCard.hidden = true;
    recommendationCard.hidden = true;
    unavailable.hidden = true;
    D.notice(false);
}

function displayRecommendation(data) {
    recommendationCard.hidden = true;
    unavailable.hidden = true;
    const original = data.recommendation;
    if (!original || original.class_name !== data.disease_name) {
        unavailable.hidden = false;
        return;
    }
    const rec = D.recommendation(original);
    const healthy = rec.status === "healthy";
    setText("recommendationDisease", `${rec.crop} - ${rec.display_name}`);
    setText("recommendationPriority", D.priority(rec.priority));
    byId("recommendationPriority").dataset.level =
        rec.priority === "prompt_expert_review" ? "urgent" : "normal";
    setText("symptomsHeading", t(healthy ? "disease.meaning" : "disease.symptoms"));
    setText("managementHeading", t(healthy ? "disease.routine_care" : "disease.management"));
    D.fill("recommendationSymptoms", rec.symptoms);
    D.fill("recommendationManagement", rec.management);
    D.fill("recommendationPrevention", rec.prevention);
    D.sources("recommendationSources", rec.sources);
    setText("recommendationDisclaimer", rec.disclaimer);
    setText("recommendationChemicalGuidance", rec.chemical_guidance);
    setText("recommendationLocalGuidance", rec.local_guidance?.text);
    recommendationCard.hidden = false;
}

function displayPrediction(data) {
    const confidence = Number(data.confidence);
    if (!Number.isFinite(confidence) || confidence < 0 || confidence > 100 ||
        !Array.isArray(data.top_predictions)) {
        throw new Error("Invalid prediction response.");
    }
    const translated = D.entry(data.disease_name);
    setText("predictedDisease", translated?.display_name || data.disease);
    setText("predictedCrop", t("detect.crop", {crop: translated?.crop || data.crop}));
    setText("confidenceValue", `${confidence.toFixed(2)}%`);
    byId("confidenceBar").value = confidence;

    const list = byId("topPredictions");
    list.replaceChildren();
    let missing = !translated;
    for (const item of data.top_predictions.slice(0, 3)) {
        const row = document.createElement("li");
        const name = document.createElement("span");
        const score = document.createElement("strong");
        const translatedItem = D.entry(item.class_name);
        missing ||= !translatedItem;
        name.textContent = D.label(item.class_name, `${item.crop} - ${item.disease}`);
        score.textContent = `${Number(item.confidence).toFixed(2)}%`;
        row.append(name, score);
        list.appendChild(row);
    }
    D.notice(missing);
    predictionCard.hidden = false;
}

function renderResult() {
    renderFile();
    showMessage(messageKey);
    if (lastResult) {
        displayPrediction(lastResult);
        displayRecommendation(lastResult);
    }
}

choose.addEventListener("click", () => {
    if (!busy) input.click();
});

input.addEventListener("change", () => {
    if (busy) return;
    const file = input.files[0];
    if (imageURL) {
        URL.revokeObjectURL(imageURL);
        imageURL = null;
    }
    preview.hidden = true;
    lastResult = null;
    clearCards();
    showMessage("");
    renderFile();
    if (!file) return;
    if (!["image/jpeg", "image/png"].includes(file.type)) {
        showMessage("detect.invalid_type");
        return;
    }
    if (file.size > MAX_FILE_SIZE) {
        showMessage("detect.too_large");
        return;
    }
    imageURL = URL.createObjectURL(file);
    preview.src = imageURL;
    preview.hidden = false;
});

button.addEventListener("click", async () => {
    if (busy) return;
    const file = input.files[0];
    if (!file || !imageURL) {
        showMessage("detect.select_first");
        return;
    }
    busy = true;
    button.disabled = input.disabled = choose.disabled = true;
    lastResult = null;
    clearCards();
    showMessage("detect.loading");
    try {
        const data = await detectPlantDisease(file);
        displayPrediction(data);
        displayRecommendation(data);
        lastResult = data;
        showMessage("detect.complete");
    } catch (error) {
        const message = error?.message || "";
        clearCards();
        const key = ({
            "Please login first": "detect.login",
            "Image exceeds 10 MB limit": "detect.too_large",
            "Upload exceeds the allowed size": "detect.too_large",
            "Image is too large": "detect.too_large",
            "Invalid image format": "detect.invalid_type",
            "AI detection is temporarily unavailable": "detect.unavailable",
            "Disease guidance is temporarily unavailable": "detect.unavailable"
        })[message] || "detect.error";
        showMessage(key);
    } finally {
        busy = false;
        button.disabled = input.disabled = choose.disabled = false;
    }
});

window.addEventListener("agrocare:languagechange", renderResult);
window.addEventListener("agrocare:diseasecatalogready", renderResult);
renderResult();
