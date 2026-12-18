package eccs.com.modules.pos.pagos.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.middleware.JsonParserMiddleware;
import eccs.com.modules.pos.pagos.dto.AgregarVentaAlCorteRequestDto;
import eccs.com.modules.pos.pagos.dto.AuthNipDTO;
import eccs.com.modules.pos.pagos.dto.CuponValidarRequestDto;
import eccs.com.modules.pos.pagos.dto.PagoMontoRequestDto;
import eccs.com.modules.pos.pagos.dto.PagosInsertRequestDto;
import eccs.com.modules.pos.pagos.query.PagosQuery;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import static eccs.com.modules.pos.util.AuthErrorUtil.esErrorCredenciales;

@Service
@RequiredArgsConstructor
public class PagosServiceImpl implements PagosService {

    private final PagosQuery pagosQuery;
    private final JsonParserMiddleware jsonParserMiddleware;

    @Override
    public ResponseDto<Object> authNip(AuthNipDTO request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                pagosQuery.authNip(request.getId(), request.getNip())
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CONTROL INVENTARIOS - FOLIO");
            response.setMensaje("CONSULTA DE MANERA EXITOSA");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CONTROL INVENTARIOS - FOLIO");
            response.setMensaje(esErrorCredenciales(e)
                ? "Usuario o contraseña incorrecta"
                : "Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> getDataPago(Integer id_venta) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(pagosQuery.getDataPago(id_venta));
            response.setSuccess(true);
            response.setTitulo("ECCS - CONTROL VENTAS - PAGOS");
            response.setMensaje("Información de pago de la venta obtenida exitosamente.");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CONTROL VENTAS - PAGOS");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> insertPago(PagosInsertRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                pagosQuery.insertPago(
                    request.getId_sucursal(),
                    request.getId(),
                    request.getId_empleado(),
                    request.getId_sat_forma_pago(),
                    request.getImporte()
                )
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CONTROL VENTAS - PAGOS");
            response.setMensaje("Pago registrado exitosamente.");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CONTROL VENTAS - PAGOS");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> validarCupon(CuponValidarRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                pagosQuery.validarCupon(
                    request.getCodigo(),
                    request.getId_sucursal(),
                    request.getId_venta(),
                    request.getId_empleado()
                )
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CONTROL VENTAS - PAGOS");
            response.setMensaje("Validación de cupón realizada.");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CONTROL VENTAS - PAGOS");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> pagoEfectivo(PagoMontoRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                pagosQuery.pagoEfectivo(
                    request.getId_venta(),
                    request.getId_empleado(),
                    request.getMonto()
                )
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CONTROL VENTAS - PAGOS");
            response.setMensaje("Pago en efectivo procesado.");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CONTROL VENTAS - PAGOS");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> pagoTarjeta(PagoMontoRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                pagosQuery.pagoTarjeta(
                    request.getId_venta(),
                    request.getId_empleado(),
                    request.getMonto()
                )
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CONTROL VENTAS - PAGOS");
            response.setMensaje("Pago con tarjeta procesado.");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CONTROL VENTAS - PAGOS");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> agregarVentaAlCorte(AgregarVentaAlCorteRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                pagosQuery.agregarVentaAlCorte(
                    request.getId_eccs_sucursal(),
                    request.getId_venta(),
                    request.getId_empleado()
                )
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - CONTROL VENTAS - PAGOS");
            response.setMensaje("Venta agregada al corte.");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - CONTROL VENTAS - PAGOS");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }
}
