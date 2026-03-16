package com.ruoyi.basedata.service;

import java.util.List;
import com.ruoyi.basedata.domain.MesMaterial;

/**
 * 物料信息 服务层
 * 
 * @author liansu
 */
public interface IMesMaterialService
{
    /**
     * 查询物料列表
     */
    public List<MesMaterial> selectMaterialList(MesMaterial material);

    /**
     * 通过物料ID查询物料信息
     */
    public MesMaterial selectMaterialById(Long id);

    /**
     * 校验物料编码是否唯一
     */
    public boolean checkMaterialCodeUnique(MesMaterial material);

    /**
     * 新增物料
     */
    public int insertMaterial(MesMaterial material);

    /**
     * 修改物料
     */
    public int updateMaterial(MesMaterial material);

    /**
     * 批量删除物料
     */
    public int deleteMaterialByIds(Long[] ids);
}
