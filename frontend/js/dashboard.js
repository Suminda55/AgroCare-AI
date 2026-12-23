
const SCAN_HISTORY_URL = "/api/scans/search";

const totalScansElement = document.getElementById("totalScans");
const recentScansElement = document.getElementById("recentScans");
const lastScanDateElement = document.getElementById("lastScanDate");
const recentScansBody = document.getElementById("recentScansBody");


function formatScanDate(dateValue, includeTime = false) {

    if (!dateValue) {
        return "--";
    }

    const date = new Date(dateValue);

    if (Number.isNaN(date.getTime())) {
        return "--";
    }

    if (includeTime) {
        return date.toLocaleString("en-LK", {
            year: "numeric",
            month: "short",
            day: "2-digit",
            hour: "2-digit",
            minute: "2-digit"
        });
    }

    return date.toLocaleDateString("en-LK", {
        year: "numeric",
        month: "short",
        day: "2-digit"
    });
}


function showTableMessage(message) {

    recentScansBody.replaceChildren();

    const row = document.createElement("tr");
    const cell = document.createElement("td");

    cell.colSpan = 6;
    cell.className = "empty-state";
    cell.textContent = message;

    row.appendChild(cell);
    recentScansBody.appendChild(row);
}


function createTextCell(value) {

    const cell = document.createElement("td");

    cell.textContent = value;

    return cell;
}


function createScanRow(scan) {

    const row = document.createElement("tr");

    // Scan ID
    row.appendChild(
        createTextCell(`#${scan.scan_id}`)
    );

    // Scan Date
    row.appendChild(
        createTextCell(
            formatScanDate(scan.scan_date, true)
        )
    );

    // Disease Name
    row.appendChild(
        createTextCell(
            scan.display_name || "Not analyzed yet"
        )
    );

    // Confidence
    let confidenceText = "--";

    if (scan.confidence !== null && scan.confidence !== undefined) {

        const confidence = Number(scan.confidence);

        if (Number.isFinite(confidence)) {
            confidenceText = `${confidence.toFixed(2)}%`;
        }
    }

    row.appendChild(
        createTextCell(confidenceText)
    );

    // Uploaded Image
    const imageCell = document.createElement("td");

    const image = document.createElement("img");

    image.src = `/api/scans/${encodeURIComponent(scan.scan_id)}/image`;
    image.alt = `Plant image for scan ${scan.scan_id}`;
    image.loading = "lazy";
    image.width = 72;
    image.height = 56;

    image.style.objectFit = "cover";
    image.style.borderRadius = "6px";
    image.style.display = "block";

    image.onerror = function () {

        const unavailable = document.createElement("span");

        unavailable.textContent = "Unavailable";

        image.replaceWith(unavailable);
    };

    imageCell.appendChild(image);

    row.appendChild(imageCell);

    const reportCell = document.createElement("td");

    const reportLink = document.createElement("a");

    reportLink.href =
        `scan-report.html?id=${encodeURIComponent(scan.scan_id)}`;

    reportLink.textContent = "View Report";

    reportLink.setAttribute(
        "aria-label",
        `View report for scan ${scan.scan_id}`
    );

    reportLink.style.color = "#246432";
    reportLink.style.fontWeight = "600";

    reportCell.appendChild(reportLink);

    row.appendChild(reportCell);

    return row;
}



const searchForm =
    document.getElementById("scanSearchForm");

const searchInput =
    document.getElementById("scanSearchInput");

const statusFilter =
    document.getElementById("scanStatusFilter");

const pageSizeInput =
    document.getElementById("scanPageSize");

const previousPageButton =
    document.getElementById("previousScanPage");

const nextPageButton =
    document.getElementById("nextScanPage");

const pageSummary =
    document.getElementById("scanPageSummary");

const searchSummary =
    document.getElementById("scanSearchSummary");

let currentPage = 1;

let totalPages = 0;

let activeQuery = {
    q: "",
    status: "all",
    page_size: "20"
};

let historyController = null;

let requestNumber = 0;


function displayScanHistory(data) {

    const scans = data.scans;

    const pagination = data.pagination;

    if (
        !Array.isArray(scans) ||
        !pagination ||
        !Number.isSafeInteger(pagination.page) ||
        !Number.isSafeInteger(pagination.total_pages) ||
        !Number.isSafeInteger(pagination.total_count)
    ) {
        throw new Error("Invalid scan history response.");
    }

    currentPage = pagination.page;

    totalPages = pagination.total_pages;

    recentScansElement.textContent = scans.length;

    lastScanDateElement.textContent =
        scans.length
            ? formatScanDate(scans[0].scan_date)
            : "--";

    searchSummary.textContent =
        `${pagination.total_count} matching scans`;

    pageSummary.textContent = totalPages
        ? `Page ${currentPage} of ${totalPages}`
        : "No results";

    recentScansBody.replaceChildren();

    if (scans.length === 0) {

        showTableMessage(
            "No scans match your search."
        );

    } else {

        for (const scan of scans) {

            recentScansBody.appendChild(
                createScanRow(scan)
            );
        }
    }
}


async function loadDashboard(page = 1) {

    if (historyController) {

        historyController.abort();
    }

    historyController = new AbortController();

    const thisRequest = ++requestNumber;

    previousPageButton.disabled = true;

    nextPageButton.disabled = true;

    recentScansElement.textContent = "--";

    lastScanDateElement.textContent = "--";

    searchSummary.textContent = "Loading scans...";

    pageSummary.textContent = "Loading...";

    showTableMessage("Loading scan history...");

    let loaded = false;

    try {

        const params = new URLSearchParams({
            ...activeQuery,
            page: String(page)
        });

        const response = await fetch(
            `${SCAN_HISTORY_URL}?${params.toString()}`,
            {
                credentials: "same-origin",
                cache: "no-store",
                headers: {
                    "Accept": "application/json"
                },
                signal: historyController.signal
            }
        );

        const data = await response.json();

        if (thisRequest !== requestNumber) {
            return;
        }

        if (!response.ok || data.success !== true) {

            throw new Error(
                response.status === 401
                    ? "Please log in to view your scans."
                    : data.message || "Unable to load scans."
            );
        }

        displayScanHistory(data);

        loaded = true;

    } catch (error) {

        if (
            error.name === "AbortError" ||
            thisRequest !== requestNumber
        ) {
            return;
        }

        searchSummary.textContent = "Scan history unavailable.";

        pageSummary.textContent = "Page --";

        showTableMessage(error.message);

    } finally {

        if (thisRequest === requestNumber) {

            previousPageButton.disabled =
                !loaded || currentPage <= 1;

            nextPageButton.disabled =
                !loaded ||
                currentPage >= totalPages ||
                currentPage >= 10000;
        }
    }
}


searchForm.addEventListener("submit", function (event) {

    event.preventDefault();

    activeQuery = {
        q: searchInput.value.trim(),
        status: statusFilter.value,
        page_size: pageSizeInput.value
    };

    loadDashboard(1);
});


document.getElementById(
    "scanClearFilters"
).addEventListener("click", function () {

    searchForm.reset();

    activeQuery = {
        q: "",
        status: "all",
        page_size: "20"
    };

    loadDashboard(1);
});


previousPageButton.addEventListener(
    "click",
    function () {

        if (currentPage > 1) {

            loadDashboard(currentPage - 1);
        }
    }
);


nextPageButton.addEventListener(
    "click",
    function () {

        if (currentPage < totalPages) {

            loadDashboard(currentPage + 1);
        }
    }
);


// Load Dashboard Data
loadDashboard();



const statisticsStatus =
    document.getElementById("statisticsStatus");

const activityChart =
    document.getElementById("scanActivity");


function isValidCount(value) {

    return Number.isSafeInteger(value) && value >= 0;
}


function displayActivity(activity) {

    if (
        !Array.isArray(activity) ||
        activity.length !== 7
    ) {
        throw new Error("Invalid activity response.");
    }

    for (const item of activity) {

        if (
            !isValidCount(item.count) ||
            !/^\d{4}-\d{2}-\d{2}$/.test(item.date)
        ) {
            throw new Error("Invalid activity entry.");
        }
    }

    const maximum = Math.max(
        1,
        ...activity.map(item => item.count)
    );

    const fragment = document.createDocumentFragment();

    let weeklyTotal = 0;

    for (const item of activity) {

        weeklyTotal += item.count;

        const row = document.createElement("li");

        const count = document.createElement("strong");

        count.className = "activity-count";
        count.textContent = item.count;

        const track = document.createElement("div");

        track.className = "activity-track";
        track.setAttribute("aria-hidden", "true");

        const bar = document.createElement("div");

        bar.className = "activity-bar";

        bar.style.height =
            `${(item.count / maximum) * 100}%`;

        track.appendChild(bar);

        const label = document.createElement("span");

        label.className = "activity-date";

        const date = new Date(
            `${item.date}T00:00:00Z`
        );

        label.textContent = date.toLocaleDateString(
            "en-LK",
            {
                day: "numeric",
                month: "short",
                timeZone: "UTC"
            }
        );

        row.setAttribute(
            "aria-label",
            `${label.textContent}: ${item.count} scans`
        );

        row.append(count, track, label);

        fragment.appendChild(row);
    }

    activityChart.replaceChildren(fragment);

    document.getElementById(
        "weeklyScanTotal"
    ).textContent = `${weeklyTotal} scans`;
}


function displayStatistics(data) {

    const stats = data.statistics;

    if (!stats) {
        throw new Error("Statistics are missing.");
    }

    const counts = [
        stats.total_scans,
        stats.healthy_predictions,
        stats.disease_predictions,
        stats.unclassified_scans,
        stats.confidence_sample_count
    ];

    if (!counts.every(isValidCount)) {

        throw new Error("Invalid statistics counts.");
    }

    if (
        stats.total_scans !==
        stats.healthy_predictions +
        stats.disease_predictions +
        stats.unclassified_scans
    ) {

        throw new Error("Statistics totals do not match.");
    }

    const confidence = stats.average_confidence;

    if (
        confidence !== null &&
        (
            !Number.isFinite(confidence) ||
            confidence < 0 ||
            confidence > 100
        )
    ) {

        throw new Error("Invalid confidence value.");
    }

    displayActivity(stats.daily_activity);

    totalScansElement.textContent =
        stats.total_scans;

    document.getElementById(
        "healthyScans"
    ).textContent = stats.healthy_predictions;

    document.getElementById(
        "diseaseScans"
    ).textContent = stats.disease_predictions;

    document.getElementById(
        "unclassifiedScans"
    ).textContent = stats.unclassified_scans;

    document.getElementById(
        "averageConfidence"
    ).textContent = confidence === null
        ? "--"
        : `${confidence.toFixed(2)}%`;

    document.getElementById(
        "confidenceSampleCount"
    ).textContent =
        `Based on ${stats.confidence_sample_count} predictions`;

    statisticsStatus.textContent = "";
    statisticsStatus.hidden = true;
}


async function loadStatistics() {

    try {

        const response = await fetch(
            "/api/scans/statistics",
            {
                headers: {
                    "Accept": "application/json"
                },
                credentials: "same-origin",
                cache: "no-store"
            }
        );

        const data = await response.json();

        if (!response.ok || data.success !== true) {

            throw new Error(
                response.status === 401
                    ? "Please log in to view your statistics."
                    : "Unable to load scan statistics."
            );
        }

        displayStatistics(data);

    } catch (error) {

        statisticsStatus.hidden = false;

        statisticsStatus.textContent =
            error.message || "Statistics unavailable.";
    }
}


loadStatistics();
