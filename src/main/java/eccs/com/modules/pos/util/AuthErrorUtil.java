package eccs.com.modules.pos.util;

import java.sql.SQLException;

public final class AuthErrorUtil {

    private AuthErrorUtil() {
    }

    public static boolean esErrorCredenciales(Throwable error) {
        for (Throwable cause = error; cause != null; cause = cause.getCause()) {
            if (cause instanceof SQLException sqlException
                    && "P0001".equals(sqlException.getSQLState())
                    && sqlException.getMessage() != null
                    && sqlException.getMessage().startsWith(
                        "ERROR: no se encontro la venta revisar  |Comprobante |Sucursal .")) {
                return true;
            }
        }
        return false;
    }
}
