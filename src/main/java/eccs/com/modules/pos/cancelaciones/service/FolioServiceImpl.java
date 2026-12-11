package eccs.com.modules.pos.cancelaciones.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.middleware.JsonParserMiddleware;
import eccs.com.modules.pos.cancelaciones.dto.DataRequestDto;
import eccs.com.modules.pos.cancelaciones.dto.FolioRequestDto;
import eccs.com.modules.pos.cancelaciones.dto.AuthRequestDTO;
import eccs.com.modules.pos.cancelaciones.dto.CancelarRequestDTO;
import eccs.com.modules.pos.cancelaciones.query.FolioQuery;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import static eccs.com.modules.pos.util.AuthErrorUtil.esErrorCredenciales;
import static eccs.com.modules.pos.util.AuthErrorUtil.esErrorEmpleadoNoEncontrado;

@Service("controlventasCancelacionesServiceImpl")
@RequiredArgsConstructor
public class FolioServiceImpl implements FolioService {

    private final FolioQuery folioQuery;
    private final JsonParserMiddleware jsonParserMiddleware;

    @Override
    public ResponseDto<Object> buscarFolio(FolioRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                folioQuery.buscarFolio(request.getFolio(),  request.getId_eccs_sucursal())
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CONTROL INVENTARIOS - FOLIO");
            response.setMensaje("CONSULTA DE MANERA EXITOSA");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CONTROL INVENTARIOS - FOLIO");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> authGerente(AuthRequestDTO request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                folioQuery.authGerente(request.getUsuario(), request.getPass(), request.getId())
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CANCELACIONES - FOLIO");
            response.setMensaje("CONSULTA DE MANERA EXITOSA");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CANCELACIONES - FOLIO");
            response.setMensaje(esErrorCredenciales(e) || esErrorEmpleadoNoEncontrado(e)
                ? "Usuario o contraseña incorrecta"
                : "Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> buscardata(DataRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                folioQuery.buscardata(request.getId_eccs_sucursal(), request.getFecha_inicio(), request.getFecha_fin())
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CANCELACIONES - FOLIO");
            response.setMensaje("CONSULTA DE MANERA EXITOSA");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CANCELACIONES - FOLIO");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

        @Override
    public ResponseDto<Object> cancelarVenta(CancelarRequestDTO request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                folioQuery.cancelarVenta(request.getMotivo_cancelacion(), request.is_producto_cancelacion_fue_elaborado(), request.getId_empleado(), request.getId_venta())
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CANCELACIONES - FOLIO");
            response.setMensaje("CONSULTA DE MANERA EXITOSA");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CANCELACIONES - FOLIO");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }
}
