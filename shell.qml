//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import "services"
import "modules/bar"
import "modules/notifications"

ShellRoot {
    id: root

    // ==========================================
    // IPC HANDLER: Main Bar Module Control
    // ==========================================
    IpcHandler {
        target: "bar"

        function toggle(name: string): string {
            var targetModule = name.trim().toLowerCase();
            var matched = false;

            for (var i = 0; i < screenVariants.instances.length; i++) {
                var bar = screenVariants.instances[i];
                if (!bar) continue;

                var isTarget = SwayService.focusedOutputName !== ""
                    ? (bar.screen && bar.screen.name === SwayService.focusedOutputName)
                    : (i === 0);

                if (isTarget) {
                    matched = true;
                    if (bar.activeModule === targetModule) {
                        bar.activeModule = "";
                    } else {
                        bar.activeModule = targetModule;
                    }
                } else {
                    bar.activeModule = "";
                }
            }

            if (!matched && screenVariants.instances.length > 0) {
                var firstBar = screenVariants.instances[0];
                if (firstBar) {
                    firstBar.activeModule = (firstBar.activeModule === targetModule) ? "" : targetModule;
                }
            }
            return "OK";
        }

        function close(): string {
            for (var i = 0; i < screenVariants.instances.length; i++) {
                var bar = screenVariants.instances[i];
                if (bar) bar.activeModule = "";
            }
            return "Closed";
        }

        function setStyle(style: string): string {
            BarStyleService.setStyle(style);
            return BarStyleService.currentStyle;
        }

        function cycleStyle(): string {
            return BarStyleService.cycleStyle();
        }

        function getStyle(): string {
            return BarStyleService.currentStyle;
        }

        function setAnim(style: string): string {
            AnimationService.setStyle(style);
            return AnimationService.currentStyle;
        }

        function cycleAnim(): string {
            return AnimationService.cycleStyle();
        }

        function getAnim(): string {
            return AnimationService.currentStyle;
        }

        function setTheme(theme: string): string {
            ThemeService.setTheme(theme);
            return ThemeService.currentTheme;
        }

        function cycleTheme(): string {
            return ThemeService.cycleTheme();
        }

        function getTheme(): string {
            return ThemeService.currentTheme;
        }
    }

    // ==========================================
    // IPC HANDLER: Theme Preset Control
    // ==========================================
    IpcHandler {
        target: "theme"

        function set(theme: string): string {
            ThemeService.setTheme(theme);
            return ThemeService.currentTheme;
        }

        function cycle(): string {
            return ThemeService.cycleTheme();
        }

        function get(): string {
            return ThemeService.currentTheme;
        }
    }

    // ==========================================
    // IPC HANDLER: Animation Preset Control
    // ==========================================
    IpcHandler {
        target: "anim"

        function set(style: string): string {
            AnimationService.setStyle(style);
            return AnimationService.currentStyle;
        }

        function cycle(): string {
            return AnimationService.cycleStyle();
        }

        function get(): string {
            return AnimationService.currentStyle;
        }
    }

    // ==========================================
    // IPC HANDLER: Screenshot Toast Control
    // ==========================================
    IpcHandler {
        target: "screenshot"

        function display(path: string): string {
            ScreenshotService.showToast(path);
            return "OK";
        }

        function hide(): string {
            ScreenshotService.hideToast();
            return "OK";
        }
    }

    // ==========================================
    // IPC HANDLER: Screen Recorder Control
    // ==========================================
    IpcHandler {
        target: "recorder"

        function start(mode: string): string {
            RecordingService.onExternalStart(mode);
            return "OK";
        }

        function stop(path: string): string {
            RecordingService.onExternalStop(path);
            return "OK";
        }

        function status(): string {
            return RecordingService.isRecording ? "recording" : "idle";
        }
    }

    // ==========================================
    // MULTI-MONITOR FLOATING BAR INSTANCES
    // ==========================================
    Variants {
        id: screenVariants
        model: Quickshell.screens

        delegate: BarWindow {}
    }

    // ==========================================
    // FLOATING SCREENSHOT TOAST INSTANCES
    // ==========================================
    Variants {
        model: Quickshell.screens

        delegate: ScreenshotToast {}
    }
}
