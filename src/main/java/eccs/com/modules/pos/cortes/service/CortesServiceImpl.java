package eccs.com.modules.pos.cortes.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.middleware.JsonParserMiddleware;
import eccs.com.modules.pos.cortes.dto.AbrirCorteRequestDto;
import eccs.com.modules.pos.cortes.dto.AuthRequestDTO;
import eccs.com.modules.pos.cortes.dto.CerrarCorteRequestDto;
import eccs.com.modules.pos.cortes.query.CortesQuery;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import static eccs.com.modules.pos.util.AuthErrorUtil.esErrorCredenciales;
import static eccs.com.modules.pos.util.AuthErrorUtil.esErrorEmpleadoNoEncontrado;

@Service
@RequiredArgsConstructor
public class CortesServiceImpl implements CortesService {

    private final CortesQuery cortesQuery;
    private final JsonParserMiddleware jsonParserMiddleware;
    @Override
    public ResponseDto<Object> authGerente(AuthRequestDTO request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                cortesQuery.authGerente(request.getUsuario(), request.getPass(), request.getId())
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
    public ResponseDto<Object> getDataCorte(int id ) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                cortesQuery.getCatalogoCortes(
                   id
                )
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CONTROL VENTAS - CORTES");
            response.setMensaje("Información del corte.");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CONTROL VENTAS - CORTES");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> getDataCorteParcial(int id) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                cortesQuery.getDataCorteParcial(id)
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CONTROL VENTAS - CORTES");
            response.setMensaje("Información del corte parcial.");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CONTROL VENTAS - CORTES");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> getValidarCorteAbierto(int idSucursal) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                cortesQuery.getValidarCorteAbierto(idSucursal)
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CONTROL VENTAS - CORTES");
            response.setMensaje("VALIDACIÓN DE CORTE ABIERTO");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CONTROL VENTAS - CORTES");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> getAbrirCorte(AbrirCorteRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                cortesQuery.getAbrirCorte(
                    request.getId_eccs_sucursal(),
                    request.getId_eccs_empleado(),
                    request.getMonto()
                )
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CONTROL VENTAS - CORTES");
            response.setMensaje("CORTE ABIERTO DE MANERA EXITOSA");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CONTROL VENTAS - CORTES");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> getCerrarCorte(CerrarCorteRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                cortesQuery.getCerrarCorte(
                    request.getId_eccs_sucursal(),
                    request.getId_eccs_empleado(), 
                    request.getId()
                )
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CONTROL VENTAS - CORTES");
            response.setMensaje("CORTE CERRADO DE MANERA EXITOSA");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CONTROL VENTAS - CORTES");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

}
