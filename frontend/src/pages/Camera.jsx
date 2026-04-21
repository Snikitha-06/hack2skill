import { useState, useRef } from 'react';
import { Camera as CameraIcon, Image, Save, CheckCircle } from 'lucide-react';
import PageHeader from '../components/PageHeader';
import FoodCard from '../components/FoodCard';
import NutritionSummary from '../components/NutritionSummary';
import { analyzeFoodFromImage } from '../services/geminiService';

export default function CameraPage() {
  const [preview, setPreview] = useState(null);
  const [analyzing, setAnalyzing] = useState(false);
  const [items, setItems] = useState([]);
  const [saved, setSaved] = useState(false);
  const [error, setError] = useState('');
  const fileRef = useRef(null);
  const cameraRef = useRef(null);

  const handleFile = async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;

    setPreview(URL.createObjectURL(file));
    setItems([]);
    setSaved(false);
    setError('');
    setAnalyzing(true);

    try {
      const base64 = await fileToBase64(file);
      const result = await analyzeFoodFromImage(base64, file.type);
      setItems(result);
    } catch (err) {
      setError('Could not analyze the image. Please try a clearer photo.');
    }
    setAnalyzing(false);
  };

  const fileToBase64 = (file) =>
    new Promise((resolve, reject) => {
      const reader = new FileReader();
      reader.onload = () => resolve(reader.result.split(',')[1]);
      reader.onerror = reject;
      reader.readAsDataURL(file);
    });

  const saveToDiary = () => {
    const existing = JSON.parse(localStorage.getItem('nutrisense_diary') || '[]');
    const timestamped = items.map(i => ({ ...i, timestamp: new Date().toISOString() }));
    localStorage.setItem('nutrisense_diary', JSON.stringify([...existing, ...timestamped]));
    setSaved(true);
  };

  return (
    <div className="min-h-screen bg-surface pb-10">
      <div className="max-w-lg mx-auto px-5 pt-6 animate-fade-in">
        <PageHeader title="Snap & Know" />

        {/* Image Preview */}
        <div className="w-full h-64 bg-white rounded-card shadow-card overflow-hidden mb-4 flex items-center justify-center">
          {preview ? (
            <img src={preview} alt="Food" className="w-full h-full object-cover" />
          ) : (
            <div className="text-center">
              <div className="text-6xl text-gray-200 mb-3">🍽️</div>
              <p className="text-text-secondary text-sm">Take or select a food photo</p>
            </div>
          )}
        </div>

        {/* Buttons */}
        <div className="grid grid-cols-2 gap-3 mb-6">
          <input ref={cameraRef} type="file" accept="image/*" capture="environment" onChange={handleFile} className="hidden" />
          <input ref={fileRef} type="file" accept="image/*" onChange={handleFile} className="hidden" />

          <button
            onClick={() => cameraRef.current?.click()}
            className="py-3 gradient-primary text-white rounded-btn font-semibold text-sm flex items-center justify-center gap-2 hover:opacity-90 transition-opacity shadow-elevated"
          >
            <CameraIcon size={18} /> Camera
          </button>
          <button
            onClick={() => fileRef.current?.click()}
            className="py-3 bg-white text-primary-500 border-2 border-primary-500 rounded-btn font-semibold text-sm flex items-center justify-center gap-2 hover:bg-primary-50 transition-colors"
          >
            <Image size={18} /> Gallery
          </button>
        </div>

        {/* Loader */}
        {analyzing && (
          <div className="flex flex-col items-center py-8 animate-fade-in">
            <div className="w-16 h-16 bg-white rounded-full shadow-card flex items-center justify-center">
              <div className="w-10 h-10 border-3 border-primary-200 border-t-primary-500 rounded-full animate-spin" />
            </div>
            <p className="text-text-primary mt-4 font-medium">🧠 Analyzing your food...</p>
            <p className="text-text-secondary text-sm">Detecting items and estimating nutrition</p>
          </div>
        )}

        {/* Error message */}
        {error && (
          <div className="mb-4 bg-red-50 border border-red-200 rounded-btn p-3 text-red-700 text-sm animate-scale-in">
            ⚠️ {error}
          </div>
        )}

        {/* Tips */}
        {!preview && items.length === 0 && (
          <div className="bg-blue-50/50 border border-blue-100 rounded-card p-4 animate-slide-up">
            <h3 className="font-semibold text-sm mb-3">📸 Tips for best results:</h3>
            <ul className="space-y-2 text-text-secondary text-sm">
              <li className="flex gap-2"><span className="text-blue-500">•</span> Good lighting helps AI detect food better</li>
              <li className="flex gap-2"><span className="text-blue-500">•</span> Include the full plate in the frame</li>
              <li className="flex gap-2"><span className="text-blue-500">•</span> Works great with thalis and mixed plates</li>
              <li className="flex gap-2"><span className="text-blue-500">•</span> AI estimates portions from visual size</li>
            </ul>
          </div>
        )}

        {/* Results */}
        {items.length > 0 && (
          <div className="animate-slide-up">
            <NutritionSummary items={items} />
            <h3 className="font-semibold text-lg mt-5 mb-3">Detected Items</h3>
            {items.map((item, i) => <FoodCard key={i} item={item} />)}
            <button
              onClick={saveToDiary}
              disabled={saved}
              className={`w-full py-3.5 rounded-btn font-semibold text-sm flex items-center justify-center gap-2 mt-4 transition-all ${
                saved ? 'bg-gray-300 text-white cursor-not-allowed' : 'gradient-primary text-white hover:opacity-90 shadow-elevated'
              }`}
            >
              {saved ? <><CheckCircle size={18} /> Saved to Diary ✓</> : <><Save size={18} /> Save to Diary</>}
            </button>
          </div>
        )}
      </div>
    </div>
  );
}
