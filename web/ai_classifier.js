let modelPromise = null;

// Charger le modèle une seule fois.
async function loadClothingModel() {
    if (!modelPromise) {
        const base = new URL("model/", document.baseURI);

        modelPromise = tmImage.load(
            new URL("model.json", base).href,
            new URL("metadata.json", base).href
        ).catch(error => {
            modelPromise = null;
            throw error;
        });
    }

    return modelPromise;
}

// Analyser localement une image sélectionnée.
window.classifyClothing = async function (dataUrl) {
    const model = await loadClothingModel();

    const image = new Image();
    image.src = dataUrl;
    await image.decode();

    const predictions = await model.predict(image, false);

    if (!predictions.length) {
        throw new Error("Aucune prédiction");
    }

    const best = predictions.reduce((a, b) =>
        a.probability > b.probability ? a : b
    );

    console.log("Prédictions IA :", predictions);

    return JSON.stringify({
        category: best.className,
        confidence: best.probability
    });
};