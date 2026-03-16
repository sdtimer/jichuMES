package com.ruoyi.basedata.domain;

import javax.validation.constraints.NotBlank;
import javax.validation.constraints.Size;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 员工信息表 mes_employee
 * 
 * @author liansu
 */
public class MesEmployee extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 员工ID */
    private Long id;

    /** 员工编号 */
    @Excel(name = "员工编号")
    private String empCode;

    /** 员工姓名 */
    @Excel(name = "员工姓名")
    private String empName;

    /** 联系电话 */
    @Excel(name = "联系电话")
    private String phone;

    /** 电子邮箱 */
    @Excel(name = "电子邮箱")
    private String email;

    /** 所属车间ID */
    private Long workshopId;

    /** 所属车间名称（非数据库字段） */
    @Excel(name = "所属车间")
    private String workshopName;

    /** 默认产线ID */
    private Long lineId;

    /** 默认产线名称（非数据库字段） */
    @Excel(name = "默认产线")
    private String lineName;

    /** 默认班次ID */
    private Long shiftId;

    /** 默认班次名称（非数据库字段） */
    @Excel(name = "默认班次")
    private String shiftName;

    /** 岗位(OPERATOR/INSPECTOR/SUPERVISOR) */
    @Excel(name = "岗位")
    private String position;

    /** 关联系统用户ID */
    private Long userId;

    /** 关联系统用户名（非数据库字段） */
    @Excel(name = "系统用户")
    private String userName;

    /** 状态（0停用 1正常） */
    @Excel(name = "状态", readConverterExp = "0=停用,1=正常")
    private Integer status;

    /** 排序 */
    private Integer sortOrder;

    /** 删除标记 */
    private Integer delFlag;

    public Long getId()
    {
        return id;
    }

    public void setId(Long id)
    {
        this.id = id;
    }

    @NotBlank(message = "员工编号不能为空")
    @Size(min = 0, max = 32, message = "员工编号长度不能超过32个字符")
    public String getEmpCode()
    {
        return empCode;
    }

    public void setEmpCode(String empCode)
    {
        this.empCode = empCode;
    }

    @NotBlank(message = "员工姓名不能为空")
    @Size(min = 0, max = 64, message = "员工姓名长度不能超过64个字符")
    public String getEmpName()
    {
        return empName;
    }

    public void setEmpName(String empName)
    {
        this.empName = empName;
    }

    public String getPhone()
    {
        return phone;
    }

    public void setPhone(String phone)
    {
        this.phone = phone;
    }

    public String getEmail()
    {
        return email;
    }

    public void setEmail(String email)
    {
        this.email = email;
    }

    public Long getWorkshopId()
    {
        return workshopId;
    }

    public void setWorkshopId(Long workshopId)
    {
        this.workshopId = workshopId;
    }

    public String getWorkshopName()
    {
        return workshopName;
    }

    public void setWorkshopName(String workshopName)
    {
        this.workshopName = workshopName;
    }

    public Long getLineId()
    {
        return lineId;
    }

    public void setLineId(Long lineId)
    {
        this.lineId = lineId;
    }

    public String getLineName()
    {
        return lineName;
    }

    public void setLineName(String lineName)
    {
        this.lineName = lineName;
    }

    public Long getShiftId()
    {
        return shiftId;
    }

    public void setShiftId(Long shiftId)
    {
        this.shiftId = shiftId;
    }

    public String getShiftName()
    {
        return shiftName;
    }

    public void setShiftName(String shiftName)
    {
        this.shiftName = shiftName;
    }

    public String getPosition()
    {
        return position;
    }

    public void setPosition(String position)
    {
        this.position = position;
    }

    public Long getUserId()
    {
        return userId;
    }

    public void setUserId(Long userId)
    {
        this.userId = userId;
    }

    public String getUserName()
    {
        return userName;
    }

    public void setUserName(String userName)
    {
        this.userName = userName;
    }

    public Integer getStatus()
    {
        return status;
    }

    public void setStatus(Integer status)
    {
        this.status = status;
    }

    public Integer getSortOrder()
    {
        return sortOrder;
    }

    public void setSortOrder(Integer sortOrder)
    {
        this.sortOrder = sortOrder;
    }

    public Integer getDelFlag()
    {
        return delFlag;
    }

    public void setDelFlag(Integer delFlag)
    {
        this.delFlag = delFlag;
    }

    @Override
    public String toString() {
        return new ToStringBuilder(this, ToStringStyle.MULTI_LINE_STYLE)
            .append("id", getId())
            .append("empCode", getEmpCode())
            .append("empName", getEmpName())
            .append("phone", getPhone())
            .append("email", getEmail())
            .append("workshopId", getWorkshopId())
            .append("lineId", getLineId())
            .append("shiftId", getShiftId())
            .append("position", getPosition())
            .append("userId", getUserId())
            .append("status", getStatus())
            .append("sortOrder", getSortOrder())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .append("updateBy", getUpdateBy())
            .append("updateTime", getUpdateTime())
            .append("remark", getRemark())
            .toString();
    }
}
