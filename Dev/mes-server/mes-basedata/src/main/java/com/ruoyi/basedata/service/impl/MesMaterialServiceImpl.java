package com.ruoyi.basedata.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.basedata.domain.MesMaterial;
import com.ruoyi.basedata.mapper.MesMaterialMapper;
import com.ruoyi.basedata.service.IMesMaterialService;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.StringUtils;

/**
 * 物料信息 服务层实现
 * 
 * @author liansu
 */
@Service
public class MesMaterialServiceImpl implements IMesMaterialService
{
    @Autowired
    private MesMaterialMapper materialMapper;

    @Override
    public List<MesMaterial> selectMaterialList(MesMaterial material)
    {
        return materialMapper.selectMaterialList(material);
    }

    @Override
    public MesMaterial selectMaterialById(Long id)
    {
        return materialMapper.selectMaterialById(id);
    }

    @Override
    public boolean checkMaterialCodeUnique(MesMaterial material)
    {
        Long id = StringUtils.isNull(material.getId()) ? -1L : material.getId();
        MesMaterial info = materialMapper.checkMaterialCodeUnique(material.getMaterialCode());
        if (StringUtils.isNotNull(info) && info.getId().longValue() != id.longValue())
        {
            return false;
        }
        return true;
    }

    @Override
    public int insertMaterial(MesMaterial material)
    {
        return materialMapper.insertMaterial(material);
    }

    @Override
    public int updateMaterial(MesMaterial material)
    {
        return materialMapper.updateMaterial(material);
    }

    @Override
    public int deleteMaterialByIds(Long[] ids)
    {
        for (Long id : ids)
        {
            MesMaterial material = materialMapper.selectMaterialById(id);
            if (material == null)
            {
                throw new ServiceException("物料不存在");
            }
            int orderRefs = materialMapper.countOrderRefsByMaterialId(id);
            int workOrderRefs = materialMapper.countWorkOrderRefsByMaterialId(id);
            if (orderRefs > 0 || workOrderRefs > 0)
            {
                throw new ServiceException(String.format(
                    "物料【%s】已被订单/工单引用（订单:%d, 工单:%d），不允许删除",
                    material.getMaterialCode(), orderRefs, workOrderRefs));
            }
        }
        return materialMapper.deleteMaterialByIds(ids);
    }
}
