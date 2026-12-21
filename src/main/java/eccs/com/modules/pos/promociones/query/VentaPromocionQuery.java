package eccs.com.modules.pos.promociones.query;

import eccs.com.modules.pos.promociones.entity.VentaPromocionEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;

@Repository
public interface VentaPromocionQuery extends JpaRepository<VentaPromocionEntity, Long> {

    @Query(value = "SELECT * FROM \"pos\".fn_get_promociones_disponibles(:id_sucursal)", nativeQuery = true)
    List<Map<String, Object>> getPromocionesDisponibles(
        @Param("id_sucursal") Integer id_sucursal
    );

    // @Transactional: sin esto Spring Data ejecuta la consulta en una transacción de solo lectura
    // y el UPDATE de la función no se guarda. Mismo patrón que CatalogoPlataformasQuery.
    @Transactional
    @Query(value = "SELECT * FROM \"pos\".fn_update_promocion_imagen(:idPromocion, :idSucursal, :imagen)", nativeQuery = true)
    List<Map<String, Object>> updatePromocionImagen(
        @Param("idPromocion") Integer idPromocion,
        @Param("idSucursal") Integer idSucursal,
        @Param("imagen") String imagen
    );

    @Query(value = "SELECT * FROM \"pos\".fn_insertar_promocion_venta_info(:id_sucursal, :id_venta, :id_promocion, :id_empleado)", nativeQuery = true)
    List<Map<String, Object>> insertarPromocionVentaInfo(
        @Param("id_sucursal") Integer id_sucursal,
        @Param("id_venta") Integer id_venta,
        @Param("id_promocion") Integer id_promocion,
        @Param("id_empleado") Integer id_empleado
    );
}
