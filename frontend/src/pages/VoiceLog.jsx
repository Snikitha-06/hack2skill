import { useState, useRef } from 'react';
import { Mic, Square, Save, CheckCircle } from 'lucide-react';
import PageHeader from '../components/PageHeader';
import FoodCard from '../components/FoodCard';
import NutritionSummary from '../components/NutritionSummary';
import { analyzeFoodFromText } from '../services/geminiService';
import { LANGUAGES } from '../utils/constants';

export default function VoiceLog() {
  const [lang, setLang] = useState(LANGUAGES[0]);
  const [transcript, setTranscript] = useState('');
  const [listening, setListening] = useState(false);
  const [analyzing, setAnalyzing] = useState(false);
  const [items, setItems] = useState([]);
  const [saved, setSaved] = useState(false);
  const [error, setError] = useState('');
  const recognitionRef = useRef(null);

  const toggleListen = () => {
    if (listening) {
      recognitionRef.current?.stop();
      setListening(false);
      return;
    }

    const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
    if (!SpeechRecognition) {
      alert('Speech recognition is not supported in this browser. Please use Chrome.');
      return;
    }

    const recognition = new SpeechRecognition();
    recognition.lang = lang.code;
    recognition.continuous = true;
    recognition.interimResults = true;

    recognition.onresult = (event) => {
      let text = '';
      for (let i = 0; i < event.results.length; i++) {
        text += event.results[i][0].transcript;
      }
      setTranscript(text);
    };

    recognition.onend = () => {
      setListening(false);
    };

    recognition.onerror = () => {
      setListening(false);
    };

    recognitionRef.current = recognition;
    recognition.start();
    setListening(true);
    setTranscript('');
    setItems([]);
    setSaved(false);
  };

  const analyze = async () => {
    if (!transcript.trim()) return;
    setAnalyzing(true);
    setError('');
    try {
      const result = await analyzeFoodFromText(transcript);
      setItems(result);
    } catch (err) {
      setError('Could not analyze your speech. Please try again.');
    }
    setAnalyzing(false);
  };

  const saveTodiary = () => {
    const existing = JSON.parse(localStorage.getItem('nutrisense_diary') || '[]');
    const timestamped = items.map(i => ({ ...i, timestamp: new Date().toISOString() }));
    localStorage.setItem('nutrisense_diary', JSON.stringify([...existing, ...timestamped]));
    setSaved(true);
  };

  return (
    <div className="min-h-screen bg-surface pb-10">
      <div className="max-w-lg mx-auto px-5 pt-6 animate-fade-in">
        <PageHeader title="Voice Log" />

        {/* Language picker */}
        <div className="bg-white rounded-btn shadow-card p-1 mb-6">
          <select
            value={lang.code + lang.name}
            onChange={(e) => {
              const found = LANGUAGES.find(l => l.code + l.name === e.target.value);
              if (found) setLang(found);
            }}
            className="w-full p-3 rounded-btn bg-white font-poppins text-sm focus:outline-none focus:ring-2 focus:ring-primary-500"
          >
            {LANGUAGES.map(l => (
              <option key={l.code + l.name} value={l.code + l.name}>
                {l.native}  ({l.name})
              </option>
            ))}
          </select>
        </div>

        {/* Mic button */}
        <div className="flex flex-col items-center mb-6">
          <button
            onClick={toggleListen}
            className={`w-20 h-20 rounded-full flex items-center justify-center transition-all duration-300 ${
              listening
                ? 'bg-red-500 mic-listening shadow-[0_0_24px_rgba(239,83,80,0.4)]'
                : 'gradient-primary shadow-elevated hover:scale-105'
            }`}
          >
            {listening ? <Square size={28} className="text-white" /> : <Mic size={32} className="text-white" />}
          </button>
          <p className="text-text-secondary text-sm mt-2">
            {listening ? 'Listening... Tap to stop' : 'Tap to speak'}
          </p>
        </div>

        {/* Transcript */}
        {transcript && (
          <div className="bg-white rounded-card shadow-card p-4 mb-4 animate-scale-in">
            <div className="flex items-center gap-2 mb-2">
              <span className="text-primary-500 text-sm">🎙️ You said:</span>
            </div>
            <p className="text-text-primary italic leading-relaxed">"{transcript}"</p>
            {!analyzing && items.length === 0 && (
              <button
                onClick={analyze}
                className="mt-3 w-full py-2.5 gradient-primary text-white rounded-btn font-semibold text-sm hover:opacity-90 transition-opacity"
              >
                🧠 Analyze with AI
              </button>
            )}
          </div>
        )}

        {/* Examples */}
        {!transcript && items.length === 0 && !listening && (
          <div className="bg-primary-50/50 border border-primary-100 rounded-card p-4 animate-slide-up">
            <h3 className="font-semibold text-sm mb-3">💡 Try saying:</h3>
            <div className="space-y-2 text-text-secondary text-sm">
              <p>"I had 2 rotis and dal for lunch"</p>
              <p>"Maine subah paratha aur chai liya"</p>
              <p>"Breakfast me idli sambar khaya"</p>
              <p>"I ate a bowl of rice with chicken curry"</p>
            </div>
          </div>
        )}

        {/* Loader */}
        {analyzing && (
          <div className="flex flex-col items-center py-8 animate-fade-in">
            <div className="w-12 h-12 border-3 border-primary-200 border-t-primary-500 rounded-full animate-spin" />
            <p className="text-text-primary mt-4 font-medium">🧠 AI is analyzing your meal...</p>
          </div>
        )}
        {/* Error message */}
        {error && (
          <div className="mb-4 bg-red-50 border border-red-200 rounded-btn p-3 text-red-700 text-sm animate-scale-in">
            ⚠️ {error}
          </div>
        )}

        {/* Results */}
        {items.length > 0 && (
          <div className="animate-slide-up">
            <NutritionSummary items={items} />
            <h3 className="font-semibold text-lg mt-5 mb-3">Detected Items</h3>
            {items.map((item, i) => <FoodCard key={i} item={item} />)}
            <button
              onClick={saveTodiary}
              disabled={saved}
              className={`w-full py-3.5 rounded-btn font-semibold text-sm flex items-center justify-center gap-2 mt-4 transition-all ${
                saved
                  ? 'bg-gray-300 text-white cursor-not-allowed'
                  : 'gradient-primary text-white hover:opacity-90 shadow-elevated'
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
