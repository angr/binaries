// Exported C++ methods whose parameters are Windows SDK structs and handles.
//
// windef.h declares these types by their C tags (`typedef struct tagRECT {...}
// RECT;`, `DECLARE_HANDLE(HWND)` -> `struct HWND__ *`), so the MSVC-mangled
// export names spell the tag, not the typedef: SetPos below is exported as
// ?SetPos@CControl@@QAEXUtagRECT@@_N@Z. The declarations are copied from the
// SDK headers instead of including <windows.h> so the file builds without an
// SDK.

typedef long LONG;
typedef struct tagRECT {
    LONG left;
    LONG top;
    LONG right;
    LONG bottom;
} RECT;
typedef struct tagPOINT {
    LONG x;
    LONG y;
} POINT;
struct HWND__ {
    int unused;
};
typedef struct HWND__ *HWND;

class __declspec(dllexport) CControl {
public:
    void SetPos(RECT rc, bool bNeedInvalidate);
    bool HitTest(POINT pt);
    void SetOwner(HWND hWnd);

    RECT m_rcItem;
    HWND m_hWnd;
    int m_bUpdateNeeded;
};

void CControl::SetPos(RECT rc, bool bNeedInvalidate)
{
    if (rc.right < rc.left)
        rc.right = rc.left;
    if (rc.bottom < rc.top)
        rc.bottom = rc.top;
    m_rcItem = rc;
    if (bNeedInvalidate)
        m_bUpdateNeeded = 1;
}

bool CControl::HitTest(POINT pt)
{
    return pt.x >= m_rcItem.left && pt.x < m_rcItem.right && pt.y >= m_rcItem.top && pt.y < m_rcItem.bottom;
}

void CControl::SetOwner(HWND hWnd)
{
    m_hWnd = hWnd;
}
