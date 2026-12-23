package eccs.com.modules.pos.ordenproduccion.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.middleware.JsonParserMiddleware;
import eccs.com.modules.pos.ordenproduccion.dto.OrdenPrecioTamanoRequestDto;
import eccs.com.modules.pos.ordenproduccion.query.OrdenProduccionPosQuery;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service("posOrdenProduccionPosServiceImpl")
@RequiredArgsConstructor
public class OrdenProduccionPosServiceImpl implements OrdenProduccionPosService {

    private final OrdenProduccionPosQuery ordenProduccionPosQuery;
    private final JsonParserMiddleware jsonParserMiddleware;

    @Override
    public ResponseDto<Object> getOrdenPrecioTamano(OrdenPrecioTamanoRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                ordenProduccionPosQuery.getOrdenPrecioTamano(
                    request.getId_sucursal(),
                    request.getId_venta(),
                    request.getId_equivalencia()
                )
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - POS - ORDEN PRODUCCION");
            response.setMensaje("PRECIO DEL TAMAÑO DE LA ORDEN");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - POS - ORDEN PRODUCCION");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }
}
