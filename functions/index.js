import express from "express";
import axios from "axios";
import pdf from "pdf-parse";

const app = express();
app.use(express.json());

const ROLES = [
  "Station Controller",
  "Train Operator",
  "Junior Engineer",
  "Maintenance Supervisor",
  "Finance Manager",
  "HR Executive",
  "Legal Advisor",
  "Safety Officer",
  "Environmental Officer",
  "Managing Director"
];

app.post("/summarize", async (req, res) => {
  try {
    const { pdfUrl, uid, docId } = req.body;
    if (!pdfUrl || !uid || !docId) {
      return res.status(400).json({ error: "pdfUrl, uid, and docId are required" });
    }

    // 1. Download PDF
    const response = await axios.get(pdfUrl, { responseType: "arraybuffer" });
    const pdfBuffer = Buffer.from(response.data, "binary");

    // 2. Extract text
    const pdfData = await pdf(pdfBuffer);
    const textContent = pdfData.text.substring(0, 3000); // keep it safe for API

    // 3. Call Hugging Face Summarizer
    const hfResponse = await axios.post(
      "https://api-inference.huggingface.co/models/facebook/bart-large-cnn",
      { inputs: textContent },
      {
        headers: { Authorization: `Bearer ${process.env.HF_API_KEY}` }
      }
    );

    const summary = hfResponse.data[0]?.summary_text || "No summary generated";

    // 4. Role classification
    let role = "General";
    for (const r of ROLES) {
      if (
        summary.toLowerCase().includes(r.toLowerCase()) ||
        textContent.toLowerCase().includes(r.toLowerCase())
      ) {
        role = r;
        break;
      }
    }

    // 5. Update Firestore via REST API
    await axios.patch(
      `https://firestore.googleapis.com/v1/projects/${process.env.FIREBASE_PROJECT_ID}/databases/(default)/documents/users/${uid}/documents/${docId}`,
      {
        fields: {
          summary: { stringValue: summary },
          role: { stringValue: role }
        }
      }
    );

    console.log(`✅ Processed doc ${docId} for user ${uid}`);
    return res.json({ summary, role });
  } catch (error) {
    console.error("❌ Error:", error.response?.data || error.message);
    return res.status(500).json({ error: error.message });
  }
});

// Render needs you to listen on PORT
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`🚀 Server running on port ${PORT}`);
});
