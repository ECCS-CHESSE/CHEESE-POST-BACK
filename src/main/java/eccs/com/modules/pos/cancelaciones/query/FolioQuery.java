package eccs.com.modules.pos.cancelaciones.query;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import eccs.com.modules.pos.cancelaciones.entity.FolioEntity;

import java.util.List;
import java.util.Map;

@Repository
public interface FolioQuery extends JpaRepository<FolioEntity, Long> {

    @Query(value = "SELECT * FROM \"pos\".fn_buscar_por_folio(:folio, :id_eccs_sucursal)", nativeQuery = true)
    List<Map<String, Object>> buscarFolio(@Param("folio") Integer folio, @Param("id_eccs_sucursal") Integer id_eccs_sucursal);
    
    @Query(value = "SELECT * FROM \"pos\".fn_auth_gerente(:usuario, :pass, :id)", nativeQuery = true)
    List<Map<String, Object>> authGerente(@Param("usuario") String usuario, @Param("pass") String pass, @Param("id") Integer id);

    @Query(value = "SELECT * FROM \"pos\".fn_get_catalogo_tikets_cancelacion(:id_eccs_sucursal)", nativeQuery = true)
    List<Map<String, Object>> buscardata(@Param("id_eccs_sucursal") Integer id_sucursal);

    @Query(value = "SELECT * FROM \"pos\".fn_cancelar_venta(:motivo_cancelacion, :is_producto_cancelacion_fue_elaborado, :id_empleado, :id_venta)", nativeQuery = true)
    List<Map<String, Object>> cancelarVenta(
        @Param("motivo_cancelacion") String motivo_cancelacion,
        @Param("is_producto_cancelacion_fue_elaborado") boolean is_producto_cancelacion_fue_elaborado,
        @Param("id_empleado") Integer id_empleado,
        @Param("id_venta") Integer id_venta
    );

    @Query(value = "SELECT * FROM \"controlventas\".fn_cancelar_venta(:folio)", nativeQuery = true)
    List<Map<String, Object>> cancelarVenta(@Param("folio") Integer folio);
}
