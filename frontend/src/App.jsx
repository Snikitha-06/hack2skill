import { BrowserRouter, Routes, Route } from 'react-router-dom'
import Home from './pages/Home'
import VoiceLog from './pages/VoiceLog'
import Camera from './pages/Camera'
import Describe from './pages/Describe'

export default function App() {
  return (
    <BrowserRouter>
      <div className="min-h-screen bg-surface font-poppins">
        <Routes>
          <Route path="/" element={<Home />} />
          <Route path="/voice" element={<VoiceLog />} />
          <Route path="/camera" element={<Camera />} />
          <Route path="/describe" element={<Describe />} />
        </Routes>
      </div>
    </BrowserRouter>
  )
}
