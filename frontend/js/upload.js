const input = document.getElementById("plantImage");

const preview = document.getElementById("preview");

const button = document.getElementById("detectButton");

const result = document.getElementById("result");

let imageURL = null;

input.addEventListener("change", function () {

    const file = input.files[0];

    if (imageURL) {

        URL.revokeObjectURL(imageURL);

        imageURL = null;
    }

    preview.hidden = true;

    result.textContent = "";

    if (file && file.type.startsWith("image/")) {

        imageURL = URL.createObjectURL(file);

        preview.src = imageURL;

        preview.hidden = false;

    } else {

        result.textContent = "Please select an image.";

    }

});
button.addEventListener("click", async function () {

    const file = input.files[0];

    if (!file || !imageURL) {

        result.textContent = "Please upload an image first.";

        return;
    }

    button.disabled = true;

    input.disabled = true;

    result.textContent = "Uploading image...";

    try {

        const data = await detectPlantDisease(file);

        result.textContent =
            data.message + " | " + data.prediction;

    } catch (error) {

        result.textContent = "Error: " + error.message;

    } finally {

        button.disabled = false;

        input.disabled = false;

    }

});