// Both MinGW images import std::wstring::find and rfind from libstdc++-6.dll.
// Their angr stubs need the target's wchar_t for the pointer and value arguments.
#include <string>

int main(int argc, char **argv)
{
    std::wstring text(L"angr");
    for (int i = 0; i < argc; ++i)
        text.push_back(static_cast<wchar_t>(L'a' + i));
    return static_cast<int>(text.find(L"gr", 0, 2)) + static_cast<int>(text.rfind(L'a'));
}
