package eccs.com.modules.pos.ordenproduccion.query;

import eccs.com.modules.pos.ordenproduccion.entity.OrdenProduccionPosEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;

@Repository
public interface OrdenProduccionPosQuery extends JpaRepository<OrdenProduccionPosEntity, Long> {

    @Query(value = "SELECT * FROM \"pos\".fn_get_orden_precio_tamano(:id_sucursal, :id_venta, :id_equivalencia)", nativeQuery = true)
    List<Map<String, Object>> getOrdenPrecioTamano(
        @Param("id_sucursal") Integer id_sucursal,
        @Param("id_venta") Integer id_venta,
        @Param("id_equivalencia") Integer id_equivalencia
    );
}
