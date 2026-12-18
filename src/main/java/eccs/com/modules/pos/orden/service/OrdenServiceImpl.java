package eccs.com.modules.pos.orden.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.middleware.JsonParserMiddleware;
import eccs.com.modules.pos.orden.query.OrdenQuery;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class OrdenServiceImpl implements OrdenService {

    private final OrdenQuery ordenQuery;
    private final JsonParserMiddleware jsonParserMiddleware;

    @Override
    public ResponseDto<Object> getValidarNumeroOrdenCorte(int idSucursal) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                ordenQuery.getValidarNumeroOrdenCorte(idSucursal)
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - POS - ORDEN");
            response.setMensaje("VALIDACIÓN DE NÚMERO DE ORDEN DEL CORTE");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - POS - ORDEN");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }
}
