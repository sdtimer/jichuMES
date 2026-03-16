package com.ruoyi.production.service.impl;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.production.domain.MesWorkOrder;
import com.ruoyi.production.domain.MesWorkReport;
import com.ruoyi.production.mapper.MesProductionOrderMapper;
import com.ruoyi.production.mapper.MesWorkOrderMapper;
import com.ruoyi.production.mapper.MesWorkReportMapper;
import com.ruoyi.production.service.IMesWorkReportService;
import com.ruoyi.production.util.MesCodeGenerator;

/**
 * 报工记录 服务层实现
 * 
 * @author liansu
 */
@Service
public class MesWorkReportServiceImpl implements IMesWorkReportService
{
    @Autowired
    private MesWorkReportMapper reportMapper;

    @Autowired
    private MesWorkOrderMapper workOrderMapper;

    @Autowired
    private MesProductionOrderMapper orderMapper;

    @Override
    public List<MesWorkReport> selectReportList(MesWorkReport report)
    {
        return reportMapper.selectReportList(report);
    }

    @Override
    public MesWorkReport selectReportById(Long id)
    {
        return reportMapper.selectReportById(id);
    }

    @Override
    public List<MesWorkReport> selectByWoId(Long woId)
    {
        return reportMapper.selectByWoId(woId);
    }

    @Override
    @Transactional
    public int submitReport(MesWorkReport report)
    {
        // 校验报工数量
        if (report.getOutputQty() == null || report.getOutputQty().compareTo(BigDecimal.ZERO) <= 0)
        {
            throw new ServiceException("报工数量必须大于0");
        }
        BigDecimal goodQty = report.getGoodQty() != null ? report.getGoodQty() : BigDecimal.ZERO;
        BigDecimal defectQty = report.getDefectQty() != null ? report.getDefectQty() : BigDecimal.ZERO;
        if (goodQty.compareTo(BigDecimal.ZERO) < 0 || defectQty.compareTo(BigDecimal.ZERO) < 0)
        {
            throw new ServiceException("良品数和不良数不能小于0");
        }
        if (goodQty.add(defectQty).compareTo(report.getOutputQty()) != 0)
        {
            throw new ServiceException("良品数 + 不良数 必须等于产出数量");
        }

        // 校验工单
        MesWorkOrder wo = workOrderMapper.selectWorkOrderById(report.getWoId());
        if (wo == null)
        {
            throw new ServiceException("工单不存在");
        }
        if (!"IN_PROGRESS".equals(wo.getStatus()) && !"PAUSED".equals(wo.getStatus()))
        {
            throw new ServiceException("只有生产中或暂停中的工单才能报工");
        }

        // 自动填充工单信息
        report.setWoCode(wo.getWoCode());
        report.setLineId(wo.getLineId());
        report.setShiftId(wo.getShiftId());
        report.setOperatorId(wo.getOperatorId());
        report.setOperatorName(wo.getOperatorName());
        report.setUnit(wo.getUnit());

        // 自动生成编码和报工时间
        report.setReportCode(MesCodeGenerator.generate("WR"));
        report.setReportTime(new Date());

        report.setGoodQty(goodQty);
        report.setDefectQty(defectQty);
        int result = reportMapper.insertReport(report);
        BigDecimal weight = report.getWeight() != null ? report.getWeight() : BigDecimal.ZERO;
        BigDecimal length = report.getLength() != null ? report.getLength() : BigDecimal.ZERO;
        int updated = workOrderMapper.increaseProgressAtomically(
            wo.getId(), report.getOutputQty(), goodQty, defectQty, weight, length);
        if (updated == 0)
        {
            throw new ServiceException("报工失败：工单状态已变更或累计数量超出计划，请刷新后重试");
        }

        return result;
    }
}
