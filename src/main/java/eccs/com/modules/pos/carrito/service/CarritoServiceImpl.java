package eccs.com.modules.pos.carrito.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.middleware.JsonParserMiddleware;
import eccs.com.modules.pos.carrito.dto.CarritoCantidadRequestDto;
import eccs.com.modules.pos.carrito.query.CarritoQuery;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.Map;

@Service
@RequiredArgsConstructor
public class CarritoServiceImpl implements CarritoService {

    private static final String TITULO = "ECCS - POS - CARRITO";

    private final CarritoQuery carritoQuery;
    private final JsonParserMiddleware jsonParserMiddleware;

    @Override
    public ResponseDto<Object> cambiarCantidad(CarritoCantidadRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                carritoQuery.cambiarCantidad(
                    request.getId_sucursal(),
                    request.getId_venta_info(),
                    request.getId_cantidad()
                )
            );

            // La funcion de la base no lanza excepcion: devuelve { success: false, mensaje } cuando algo falla.
            if (result instanceof Map<?, ?> json && Boolean.FALSE.equals(json.get("success"))) {
                response.setSuccess(false);
                response.setTitulo(TITULO);
                response.setMensaje(String.valueOf(json.get("mensaje")));
                response.setResponse(result);
                return response;
            }

            response.setSuccess(true);
            response.setTitulo(TITULO);
            response.setMensaje("Cantidad actualizada.");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo(TITULO);
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }
}
