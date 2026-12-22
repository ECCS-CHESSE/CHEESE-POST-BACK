package eccs.com.modules.pos.carrito.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class CarritoCantidadRequestDto {

    @NotNull private Integer id_sucursal;
    /** Id de la linea del carrito (eccs_comprobante_venta_info.id), no el de la venta. */
    @NotNull private Integer id_venta_info;
    /** Cantidad NUEVA de la linea (la que queda despues de pulsar + o -). */
    @NotNull private Integer id_cantidad;
}
