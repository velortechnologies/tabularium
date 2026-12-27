import { useEffect, useMemo, useState } from "react";
import { NavLink, Outlet } from "react-router-dom";
import { AppShellContext } from "./appShellContext";
import styles from "./AppShell.module.scss";
import { useTabulariumTrustedAuth } from "./trustedAuthContext";

export function AppShell() {
  const trustedAuth = useTabulariumTrustedAuth();
  const [ready, setReady] = useState(false);
  const ctx = useMemo(
    () => ({
      setAppReady: () => setReady(true),
    }),
    [],
  );

  useEffect(() => {
    document.body.dataset.tabulariumReady = ready ? "true" : "false";
  }, [ready]);

  return (
    <AppShellContext.Provider value={ctx}>
      <div className={styles.shell}>
        <header className={styles.topNav} data-print-hide>
          <span className={styles.brandRow}>
            <img
              className={styles.brandLogo}
              src="/tb.png?v=12"
              alt=""
              width={24}
              height={24}
            />
            <span className={styles.brand}>Tabularium</span>
          </span>
          <NavLink
            to="/entries"
            end={false}
            data-testid="top-nav-entries"
            className={({ isActive }) =>
              `${styles.navBtn} ${isActive ? styles.navBtnActive : ""}`
            }
          >
            Entries
          </NavLink>
          <NavLink
            to="/stats"
            data-testid="top-nav-stats"
            className={({ isActive }) =>
              `${styles.navBtn} ${isActive ? styles.navBtnActive : ""}`
            }
          >
            Stats
          </NavLink>
          {trustedAuth?.authenticateApi &&
          !trustedAuth.oidcAssertionAuth &&
          trustedAuth.anonymousAuth ? (
            <button
              type="button"
              className={styles.navBtn}
              data-testid="top-nav-login"
              onClick={() => trustedAuth.startPskLogin()}
            >
              Login
            </button>
          ) : null}
          {trustedAuth?.authenticateApi &&
          !trustedAuth.oidcAssertionAuth &&
          !trustedAuth.anonymousAuth ? (
            <button
              type="button"
              className={styles.navBtn}
              data-testid="top-nav-logout"
              onClick={() => trustedAuth.logoutPskSession()}
            >
              Logout
            </button>
          ) : null}
        </header>
        <main className={styles.main}>
          <Outlet />
        </main>
      </div>
    </AppShellContext.Provider>
  );
}
