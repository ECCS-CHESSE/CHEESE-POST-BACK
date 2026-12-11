package eccs.com.modules.pos.util;

import java.sql.SQLException;

public final class AuthErrorUtil {

    private AuthErrorUtil() {
    }

    public static boolean esErrorCredenciales(Throwable error) {
        return esErrorPostgres(error, "ERROR: no se encontro la venta revisar  |Comprobante |Sucursal .");
    }

    public static boolean esErrorEmpleadoNoEncontrado(Throwable error) {
        return esErrorPostgres(error, "ERROR: no se encontro empleado revisar su configuracion.");
    }

    private static boolean esErrorPostgres(Throwable error, String mensaje) {
        for (Throwable cause = error; cause != null; cause = cause.getCause()) {
            if (cause instanceof SQLException sqlException
                    && "P0001".equals(sqlException.getSQLState())
                    && sqlException.getMessage() != null
                    && sqlException.getMessage().startsWith(mensaje)) {
                return true;
            }
        }
        return false;
    }
}
