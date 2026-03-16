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
import com.ruoyi.quality.mapper.MesExceptionMapper;
import com.ruoyi.quality.service.IMesExceptionService;

/**
 * 异常记录Service实现
 * 
 * @author liansu
 */
@Service
public class MesExceptionServiceImpl implements IMesExceptionService
{
    @Autowired
    private MesExceptionMapper exceptionMapper;

    @Autowired
    private MesWorkOrderMapper workOrderMapper;

    @Override
    public List<MesException> selectExceptionList(MesException exception)
    {
        return exceptionMapper.selectExceptionList(exception);
    }

    @Override
    public MesException selectExceptionById(Long id)
    {
        return exceptionMapper.selectExceptionById(id);
    }

    @Override
    public List<MesException> selectOpenExceptions()
    {
        return exceptionMapper.selectOpenExceptions();
    }

    @Override
    @Transactional
    public int reportException(MesException exception)
    {
        // 校验必填字段
        if (exception.getTitle() == null || exception.getTitle().isEmpty())
        {
            throw new ServiceException("异常标题不能为空");
        }
        if (exception.getExceptionType() == null || exception.getExceptionType().isEmpty())
        {
            throw new ServiceException("异常类型不能为空");
        }
        // 校验异常类型
        if (!"QUALITY".equals(exception.getExceptionType()) && 
            !"EQUIPMENT".equals(exception.getExceptionType()) && 
            !"MATERIAL".equals(exception.getExceptionType()) &&
            !"SAFETY".equals(exception.getExceptionType()) &&
            !"OTHER".equals(exception.getExceptionType()))
        {
            throw new ServiceException("不支持的异常类型");
        }
        if (exception.getSeverity() == null || exception.getSeverity().isEmpty())
        {
            throw new ServiceException("严重程度不能为空");
        }
        // 校验严重程度
        if (!"LOW".equals(exception.getSeverity()) && 
            !"MEDIUM".equals(exception.getSeverity()) && 
            !"HIGH".equals(exception.getSeverity()) &&
            !"CRITICAL".equals(exception.getSeverity()))
        {
            throw new ServiceException("不支持的严重程度");
        }

        // 如果有工单ID，自动填充工单信息
        if (exception.getWoId() != null)
        {
            MesWorkOrder wo = workOrderMapper.selectWorkOrderById(exception.getWoId());
            if (wo != null)
            {
                exception.setWoCode(wo.getWoCode());
                // 如果没有设置产线信息，从工单填充
                if (exception.getLineId() == null)
                {
                    exception.setLineId(wo.getLineId());
                }
                if (exception.getLineName() == null)
                {
                    exception.setLineName(wo.getLineName());
                }
            }
        }

        // 生成异常编码
        exception.setExceptionCode(MesCodeGenerator.generate("EXC"));
        exception.setStatus("REPORTED");
        if (exception.getReportTime() == null)
        {
            exception.setReportTime(new Date());
        }

        return exceptionMapper.insertException(exception);
    }

    @Override
    @Transactional
    public int assignException(MesException assignData)
    {
        if (assignData.getId() == null)
        {
            throw new ServiceException("异常ID不能为空");
        }
        if (assignData.getAssigneeId() == null)
        {
            throw new ServiceException("处理人不能为空");
        }

        MesException exception = exceptionMapper.selectExceptionById(assignData.getId());
        if (exception == null)
        {
            throw new ServiceException("异常记录不存在");
        }
        if (!"REPORTED".equals(exception.getStatus()))
        {
            throw new ServiceException("只有已上报状态的异常才能分配处理人");
        }

        exception.setAssigneeId(assignData.getAssigneeId());
        exception.setAssigneeName(assignData.getAssigneeName());
        exception.setAssignTime(new Date());
        exception.setStatus("ASSIGNED");
        return exceptionMapper.updateException(exception);
    }

    @Override
    @Transactional
    public int handleException(MesException handleData)
    {
        if (handleData.getId() == null)
        {
            throw new ServiceException("异常ID不能为空");
        }
        if (handleData.getHandleResult() == null || handleData.getHandleResult().isEmpty())
        {
            throw new ServiceException("处理结果不能为空");
        }

        MesException exception = exceptionMapper.selectExceptionById(handleData.getId());
        if (exception == null)
        {
            throw new ServiceException("异常记录不存在");
        }
        if (!"ASSIGNED".equals(exception.getStatus()) && !"HANDLING".equals(exception.getStatus()))
        {
            throw new ServiceException("只有已分配或处理中状态的异常才能处理");
        }

        exception.setHandleResult(handleData.getHandleResult());
        exception.setHandleTime(new Date());
        exception.setStatus("HANDLING");
        return exceptionMapper.updateException(exception);
    }

    @Override
    @Transactional
    public int closeException(Long id)
    {
        MesException exception = exceptionMapper.selectExceptionById(id);
        if (exception == null)
        {
            throw new ServiceException("异常记录不存在");
        }
        if (!"HANDLING".equals(exception.getStatus()))
        {
            throw new ServiceException("只有处理中状态的异常才能关闭");
        }

        exception.setCloseTime(new Date());
        exception.setStatus("CLOSED");
        return exceptionMapper.updateException(exception);
    }

    @Override
    public int deleteExceptionByIds(Long[] ids)
    {
        for (Long id : ids)
        {
            MesException exception = exceptionMapper.selectExceptionById(id);
            if (exception == null)
            {
                throw new ServiceException("异常记录不存在");
            }
            if (!"REPORTED".equals(exception.getStatus()))
            {
                throw new ServiceException(String.format("异常【%s】状态为%s，不允许批量删除",
                    exception.getExceptionCode(), exception.getStatus()));
            }
        }
        return exceptionMapper.deleteExceptionByIds(ids);
    }

    @Override
    @Transactional
    public int deleteExceptionById(Long id)
    {
        MesException exception = exceptionMapper.selectExceptionById(id);
        if (exception == null)
        {
            throw new ServiceException("异常记录不存在");
        }
        // 只有REPORTED状态的异常才能删除
        if (!"REPORTED".equals(exception.getStatus()))
        {
            throw new ServiceException("只有已上报状态的异常才能删除");
        }
        return exceptionMapper.deleteExceptionById(id);
    }

    @Override
    public int countByStatus(String status)
    {
        return exceptionMapper.countByStatus(status);
    }

    @Override
    public int countAll()
    {
        return exceptionMapper.countAll();
    }
}
