package com.ruoyi.quality.service.impl;

import java.util.Date;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.production.domain.MesWorkOrder;
import com.ruoyi.production.mapper.MesWorkOrderMapper;
import com.ruoyi.production.util.MesCodeGenerator;
import com.ruoyi.quality.domain.MesException;
import com.ruoyi.quality.domain.MesQualityCheck;
import com.ruoyi.quality.domain.MesQualityCheckDetail;
import com.ruoyi.quality.mapper.MesExceptionMapper;
import com.ruoyi.quality.mapper.MesQualityCheckDetailMapper;
import com.ruoyi.quality.mapper.MesQualityCheckMapper;
import com.ruoyi.quality.service.IMesQualityCheckService;

/**
 * 质检记录Service实现
 * 
 * @author liansu
 */
@Service
public class MesQualityCheckServiceImpl implements IMesQualityCheckService
{
    @Autowired
    private MesQualityCheckMapper checkMapper;

    @Autowired
    private MesQualityCheckDetailMapper detailMapper;

    @Autowired
    private MesWorkOrderMapper workOrderMapper;

    @Autowired
    private MesExceptionMapper exceptionMapper;

    @Override
    public List<MesQualityCheck> selectCheckList(MesQualityCheck check)
    {
        return checkMapper.selectCheckList(check);
    }

    @Override
    public MesQualityCheck selectCheckById(Long id)
    {
        MesQualityCheck check = checkMapper.selectCheckById(id);
        if (check != null)
        {
            check.setDetails(detailMapper.selectByCheckId(id));
        }
        return check;
    }

    @Override
    public List<MesQualityCheck> selectByWoId(Long woId)
    {
        return checkMapper.selectByWoId(woId);
    }

    @Override
    @Transactional
    public int createCheck(MesQualityCheck check)
    {
        // 校验工单
        if (check.getWoId() == null)
        {
            throw new ServiceException("工单不能为空");
        }
        MesWorkOrder wo = workOrderMapper.selectWorkOrderById(check.getWoId());
        if (wo == null)
        {
            throw new ServiceException("工单不存在");
        }

        // 校验检验类型
        String checkType = check.getCheckType();
        if (checkType == null || checkType.isEmpty())
        {
            throw new ServiceException("检验类型不能为空");
        }

        // 首检: 工单必须是IN_PROGRESS状态，且每个工单只能有一条首检记录
        if ("FIRST".equals(checkType))
        {
            if (!"IN_PROGRESS".equals(wo.getStatus()))
            {
                throw new ServiceException("首检要求工单处于生产中状态");
            }
            int count = checkMapper.countByWoAndType(check.getWoId(), "FIRST");
            if (count > 0)
            {
                throw new ServiceException("该工单已存在首检记录");
            }
        }
        // 巡检: 工单必须是IN_PROGRESS状态
        else if ("PATROL".equals(checkType))
        {
            if (!"IN_PROGRESS".equals(wo.getStatus()))
            {
                throw new ServiceException("巡检要求工单处于生产中状态");
            }
        }
        // 终检: 工单必须是IN_PROGRESS或COMPLETED状态
        else if ("FINAL".equals(checkType))
        {
            if (!"IN_PROGRESS".equals(wo.getStatus()) && !"COMPLETED".equals(wo.getStatus()))
            {
                throw new ServiceException("终检要求工单处于生产中或已完工状态");
            }
        }
        else
        {
            throw new ServiceException("不支持的检验类型: " + checkType);
        }

        // 校验结果
        if (check.getResult() == null || check.getResult().isEmpty())
        {
            throw new ServiceException("检验结果不能为空");
        }
        if (!"PASS".equals(check.getResult()) && !"FAIL".equals(check.getResult()))
        {
            throw new ServiceException("检验结果只能是PASS或FAIL");
        }
        Integer sampleQty = check.getSampleQty() != null ? check.getSampleQty() : 0;
        Integer passQty = check.getPassQty() != null ? check.getPassQty() : 0;
        Integer failQty = check.getFailQty() != null ? check.getFailQty() : 0;
        if (sampleQty <= 0)
        {
            throw new ServiceException("抽样数量必须大于0");
        }
        if (passQty < 0 || failQty < 0)
        {
            throw new ServiceException("合格数和不合格数不能小于0");
        }
        if (passQty + failQty != sampleQty)
        {
            throw new ServiceException("合格数 + 不合格数 必须等于抽样数量");
        }
        if ("PASS".equals(check.getResult()) && failQty > 0)
        {
            throw new ServiceException("检验结果为PASS时，不合格数必须为0");
        }

        // 自动填充工单信息
        check.setWoCode(wo.getWoCode());
        check.setMaterialId(wo.getMaterialId());
        check.setMaterialCode(wo.getMaterialCode());
        check.setMaterialName(wo.getMaterialName());
        check.setLineId(wo.getLineId());
        check.setLineName(wo.getLineName());
        check.setSampleQty(sampleQty);
        check.setPassQty(passQty);
        check.setFailQty(failQty);

        // 生成质检编码
        check.setCheckCode(MesCodeGenerator.generate("QC"));

        // 设置检验时间
        if (check.getCheckTime() == null)
        {
            check.setCheckTime(new Date());
        }

        // 插入质检记录
        int rows = checkMapper.insertCheck(check);

        // 插入质检明细
        List<MesQualityCheckDetail> details = check.getDetails();
        if (details != null && !details.isEmpty())
        {
            for (MesQualityCheckDetail detail : details)
            {
                detail.setCheckId(check.getId());
                detail.setCreateBy(check.getCreateBy());
            }
            detailMapper.batchInsertDetails(details);
        }

        // 如果检验结果为FAIL，自动创建异常记录
        if ("FAIL".equals(check.getResult()))
        {
            autoCreateException(check, wo);
        }

        return rows;
    }

    /**
     * 质检不合格时自动创建异常记录
     */
    private void autoCreateException(MesQualityCheck check, MesWorkOrder wo)
    {
        MesException exception = new MesException();
        exception.setExceptionCode(MesCodeGenerator.generate("EXC"));
        exception.setTitle(getCheckTypeName(check.getCheckType()) + "不合格 - " + wo.getWoCode());
        exception.setExceptionType("QUALITY");
        exception.setSeverity("FIRST".equals(check.getCheckType()) ? "HIGH" : "MEDIUM");
        exception.setWoId(wo.getId());
        exception.setWoCode(wo.getWoCode());
        exception.setLineId(wo.getLineId());
        exception.setLineName(wo.getLineName());
        exception.setCheckId(check.getId());
        exception.setReporterId(check.getInspectorId());
        exception.setReporterName(check.getInspectorName());
        exception.setReportTime(new Date());
        exception.setDescription(check.getDescription());
        exception.setStatus("REPORTED");
        exception.setCreateBy(check.getCreateBy());
        exceptionMapper.insertException(exception);
    }

    private String getCheckTypeName(String checkType)
    {
        switch (checkType)
        {
            case "FIRST": return "首检";
            case "PATROL": return "巡检";
            case "FINAL": return "终检";
            default: return checkType;
        }
    }

    @Override
    @Transactional
    public int deleteCheckByIds(Long[] ids)
    {
        // 同时删除明细
        detailMapper.deleteByCheckIds(ids);
        return checkMapper.deleteCheckByIds(ids);
    }

    @Override
    @Transactional
    public int deleteCheckById(Long id)
    {
        // 同时删除明细
        detailMapper.deleteByCheckId(id);
        return checkMapper.deleteCheckById(id);
    }

    @Override
    public int countByWoAndType(Long woId, String checkType)
    {
        return checkMapper.countByWoAndType(woId, checkType);
    }

    @Override
    public int countAll()
    {
        return checkMapper.countAll();
    }

    @Override
    public int countByResult(String result)
    {
        return checkMapper.countByResult(result);
    }
}
