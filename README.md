## 🧩 SPI Project Parts

| 🚀 Part | 🧠 Module | 🎯 Function |
|:--:|:--:|:--|
| 🟢 **Part 1** | 🔵 **SPI Slave** | Receives MOSI data, decodes commands, communicates with RAM, and sends data on MISO. |
| 🟡 **Part 2** | 🟣 **RAM** | Stores write data and returns requested data during read operations. |
| 🔴 **Part 3** | 🟠 **SPI Master** | Controls SPI communication, generates clock & control signals, and initiates transactions. |
| 🟦 **Part 4** | 🟢 **Full SPI System** | Integration of Master, Slave, and RAM enabling full SPI read/write operation. |
