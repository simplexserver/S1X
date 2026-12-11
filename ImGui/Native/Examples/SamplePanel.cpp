#include "imgui.h"

void S1XBuildSamplePanel()
{
    static bool enabled = true;
    static int mode = 0;
    static float scale = 1.0f;
    static int clicks = 0;
    static const char* modes[] = { "Default", "Compact", "Expanded" };

    ImGui::Begin("S1X Custom ImGui");

    ImGui::Text("Native C++ UI panel");
    ImGui::Separator();
    ImGui::Checkbox("Enabled", &enabled);
    ImGui::SliderFloat("Scale", &scale, 0.5f, 2.0f);
    ImGui::Combo("Layout", &mode, modes, IM_ARRAYSIZE(modes));

    if (ImGui::Button("Increment"))
        ++clicks;

    ImGui::SameLine();
    ImGui::Text("Count: %d", clicks);

    ImGui::End();
}
