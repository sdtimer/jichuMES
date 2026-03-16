package com.ruoyi.basedata.mapper;

import java.util.List;
import com.ruoyi.basedata.domain.MesMaterial;

/**
 * 物料信息 数据层
 * 
 * @author liansu
 */
public interface MesMaterialMapper
{
    /**
     * 查询物料列表
     * 
     * @param material 物料信息
     * @return 物料集合
     */
    public List<MesMaterial> selectMaterialList(MesMaterial material);

    /**
     * 通过物料ID查询物料信息
     * 
     * @param id 物料ID
     * @return 物料信息
     */
    public MesMaterial selectMaterialById(Long id);

    /**
     * 校验物料编码是否唯一
     * 
     * @param materialCode 物料编码
     * @return 物料信息
     */
    public MesMaterial checkMaterialCodeUnique(String materialCode);

    /**
     * 新增物料
     * 
     * @param material 物料信息
     * @return 结果
     */
    public int insertMaterial(MesMaterial material);

    /**
     * 修改物料
     * 
     * @param material 物料信息
     * @return 结果
     */
    public int updateMaterial(MesMaterial material);

    /**
     * 批量删除物料
     * 
     * @param ids 需要删除的物料ID
     * @return 结果
     */
    public int deleteMaterialByIds(Long[] ids);

    /**
     * 统计订单对物料的引用
     *
     * @param materialId 物料ID
     * @return 引用数量
     */
    public int countOrderRefsByMaterialId(Long materialId);

    /**
     * 统计工单对物料的引用
     *
     * @param materialId 物料ID
     * @return 引用数量
     */
    public int countWorkOrderRefsByMaterialId(Long materialId);
}
