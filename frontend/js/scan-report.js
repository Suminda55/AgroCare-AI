"use strict";

const D = window.AgroCareDiseaseI18n;
const {t} = D;
const byId = id => document.getElementById(id);
const statusElement = byId("reportStatus");
const content = byId("reportContent");
const recommendationCard = byId("recommendationCard");
let currentReport = null;
let currentId = null;
let statusKey = "report.loading";

function setText(id, value) {
    byId(id).textContent = value ?? "";
}

function showStatus(key) {
    statusKey = key;
    statusElement.removeAttribute("data-i18n");
    statusElement.textContent = key ? t(key) : "";
    statusElement.hidden = !key;
}

function showRecommendations(report) {
    recommendationCard.hidden = true;
    byId("reportNoGuidance").hidden = true;
    const original = report.recommendation;
    if (!original || original.class_name !== report.class_name) {
        byId("reportNoGuidance").hidden = false;
        return;
    }
    const rec = D.recommendation(original);
    const healthy = rec.status === "healthy";
    setText("reportPriority", D.priority(rec.priority));
    byId("reportPriority").dataset.level =
        rec.priority === "prompt_expert_review" ? "urgent" : "normal";
    setText("reportSymptomsHeading", t(healthy ? "disease.meaning" : "disease.symptoms"));
    setText("reportManagementHeading", t(healthy ? "disease.routine_care" : "disease.management"));
    D.fill("reportSymptoms", rec.symptoms);
    D.fill("reportManagement", rec.management);
    D.fill("reportPrevention", rec.prevention);
    D.sources("reportSources", rec.sources);
    setText("reportDisclaimer", rec.disclaimer);
    setText("reportChemicalGuidance", rec.chemical_guidance);
    setText("reportLocalGuidance", rec.local_guidance?.text);
    recommendationCard.hidden = false;
}

function renderReport() {
    byId("reportImage").alt = t("report.image_alt");
    showStatus(statusKey);
    if (!currentReport) return;
    const report = currentReport;
    const date = new Date(report.scan_date);
    const formattedDate = report.scan_date && !Number.isNaN(date.getTime())
        ? date.toLocaleString(D.locale())
        : t("report.date_unavailable");
    setText("reportScanMetadata", t("report.metadata", {id: currentId, date: formattedDate}));
    const fallback = !report.display_name || report.display_name === "Not analyzed yet"
        ? t("report.not_analyzed") : report.display_name;
    setText("reportDisease", D.label(report.class_name, fallback));

    const status = ["healthy", "disease", "unclassified"].includes(report.prediction_status)
        ? "report." + report.prediction_status : "report.prediction_unavailable";
    setText("reportPredictionStatus", t(status));

    const confidence = report.confidence;
    const validConfidence = Number.isFinite(confidence) && confidence >= 0 && confidence <= 100;
    setText("reportConfidence", validConfidence ? `${confidence.toFixed(2)}%` : "--");
    const bar = byId("reportConfidenceBar");
    bar.value = validConfidence ? confidence : 0;
    bar.hidden = !validConfidence;
    D.notice(report.prediction_status !== "unclassified" && !D.entry(report.class_name));
    showRecommendations(report);
    content.hidden = false;
}

async function loadScanReport() {
    showStatus("report.loading");
    try {
        const id = new URLSearchParams(window.location.search).get("id");
        if (!id || !/^[1-9][0-9]*$/.test(id) || !Number.isSafeInteger(Number(id))) {
            showStatus("report.invalid_id");
            return;
        }
        const response = await fetch(`/api/scans/${encodeURIComponent(id)}/report`, {
            credentials: "same-origin",
            cache: "no-store",
            headers: {"Accept": "application/json"}
        });
        const data = await response.json();
        if (!response.ok || data.success !== true) {
            showStatus(response.status === 401 ? "report.login" : "report.unavailable");
            return;
        }
        const report = data.report;
        if (!report || Number(report.scan_id) !== Number(id) || report.inference_repeated !== false) {
            showStatus("report.unavailable");
            return;
        }
        const image = byId("reportImage");
        image.onerror = () => {
            image.hidden = true;
            byId("reportImageError").hidden = false;
        };
        image.src = `/api/scans/${encodeURIComponent(id)}/image`;
        currentId = id;
        currentReport = report;
        showStatus("");
        renderReport();
    } catch {
        currentReport = null;
        content.hidden = true;
        showStatus("report.unavailable");
    }
}
window.addEventListener("agrocare:languagechange", renderReport);
window.addEventListener("agrocare:diseasecatalogready", renderReport);
loadScanReport();
