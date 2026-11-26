# IntelliJ con las librerías nativas que necesita Minecraft (LWJGL) al ejecutar mods.
{ pkgs, ... }:

let
  # Lo que GLFW y OpenAL (incluidos en Minecraft) cargan con dlopen.
  # AWT, fuentes y freetype ya vienen en el runpath del JDK de IntelliJ.
  libPath = with pkgs; lib.makeLibraryPath [
    # OpenGL / Vulkan
    libGL
    vulkan-loader

    # Wayland
    wayland
    libxkbcommon
    libdecor

    # X11 (XWayland)
    libx11
    libxext
    libxcursor
    libxrandr
    libxinerama
    libxi
    libxrender
    libxxf86vm

    # Audio
    pipewire

    # Narrador de Minecraft (texto a voz)
    flite
  ];
in
{
  environment.systemPackages = [
    (pkgs.symlinkJoin {
      name = "intellij-idea";
      paths = [ pkgs.jetbrains.idea ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      # Lo heredan Gradle y el juego que IntelliJ lanza.
      postBuild = ''
        wrapProgram $out/bin/intellij-idea --prefix LD_LIBRARY_PATH : ${libPath}
      '';
    })
  ];
}
