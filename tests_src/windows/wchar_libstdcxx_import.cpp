// A MinGW program whose std::wstring calls stay imports from libstdc++-6.dll:
// libstdc++ declares basic_string<wchar_t> an extern template, so these
// members are not instantiated here. angr hooks such imports with its
// libstdc++ stubs, whose prototypes take the wchar_t of the target.
#include <string>

int main(int argc, char **argv)
{
    std::wstring text(L"angr");
    for (int i = 0; i < argc; ++i)
        text.push_back(static_cast<wchar_t>(L'a' + i));
    return static_cast<int>(text.find(L"gr", 0, 2)) + static_cast<int>(text.rfind(L'a'));
}
