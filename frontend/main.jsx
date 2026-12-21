import React from 'react'
import { createRoot } from 'react-dom/client'

// Điểm khởi tạo React. Các màn hình nghiệp vụ sẽ được xây dựng từ tuần 3.
function App() {
  return <main><h1>Đặt lịch và quản lý sân thể thao</h1>
    <p>Khung dự án tuần 2 đã khởi động.</p>
  </main>
}
createRoot(document.getElementById('root')).render(<App />)
