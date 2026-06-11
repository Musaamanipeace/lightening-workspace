#!/usr/bin/env bash
set -e

echo "Updating system packages..."
sudo apt-get update

echo "Installing virtual desktop dependencies..."
sudo apt-get install -y x11vnc xvfb fluxbox openbox wget curl libatk1.0-0 libatk-bridge2.0-0 libcups2 libdrm2 libgtk-3-0 libgbm1 libasound2

echo "Installing noVNC (Browser-based VNC client)..."
sudo mkdir -p /opt/novnc
sudo git clone https://github.com/novnc/noVNC.git /opt/novnc
sudo git clone https://github.com/novnc/websockify /opt/novnc/utils/websockify

echo "Downloading Polar Linux AppImage..."
mkdir -p $HOME/polar
wget -O $HOME/polar/polar.AppImage https://github.com/jamaljames/polar/releases/download/v1.3.0/polar-linux-x86_64.AppImage
chmod +x $HOME/polar/polar.AppImage

echo "Creating custom desktop execution script..."
cat << 'INNER_EOF' > $HOME/polar/start-polar.sh
#!/usr/bin/env bash
# Start virtual framebuffer screen
Xvfb :1 -screen 0 1280x1024x24 &
export DISPLAY=:1
sleep 2

# Start a lightweight window manager
fluxbox &
sleep 1

# Launch the browser-streaming VNC server on port 6080
/opt/novnc/utils/launch.sh --vnc localhost:5901 --listen 6080 &
x11vnc -display :1 -forever -shared -bg -nopw -rfbport 5901 &
sleep 2

# Launch Polar inside the virtual display
$HOME/polar/polar.AppImage --no-sandbox
INNER_EOF

chmod +x $HOME/polar/start-polar.sh
echo "Setup complete! Open a terminal inside Codespaces and run ~/polar/start-polar.sh to boot up."
