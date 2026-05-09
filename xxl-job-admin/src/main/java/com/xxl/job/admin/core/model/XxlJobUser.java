package com.xxl.job.admin.core.model;

import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

/**
 * @author xuxueli 2019-05-04 16:43:12
 */
public class XxlJobUser {

	private int id;
	private String username;		// 账号
	private String password;		// 密码
	private String repeatPassword;		// 确认密码
	private int role;				// 角色：0-普通用户、1-管理员
	private String permission;	// 权限：执行器ID列表，多个逗号分割
	private String sign;
	private String subId;			// 子系统ID，多个逗号分隔
	private String subSystems;		// 子系统JSON数组，如 [{"id":"1","name":"系统A"}]

	public String getSign() {
		return sign;
	}

	public void setSign(String sign) {
		this.sign = sign;
	}

	public String getSubId() {
		return subId;
	}

	public void setSubId(String subId) {
		this.subId = subId;
	}

	public List<String> getSubIdList() {
		if (!StringUtils.hasText(subId)) {
			return Collections.emptyList();
		}
		return new ArrayList<>(Arrays.asList(subId.split(",")));
	}

	public String getSubSystems() {
		return subSystems;
	}

	public void setSubSystems(String subSystems) {
		this.subSystems = subSystems;
	}

	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public String getUsername() {
		return username;
	}

	public void setUsername(String username) {
		this.username = username;
	}

	public String getPassword() {
		return password;
	}

	public void setPassword(String password) {
		this.password = password;
	}

	public String getRepeatPassword() {
		return repeatPassword;
	}

	public void setRepeatPassword(String repeatPassword) {
		this.repeatPassword = repeatPassword;
	}

	public int getRole() {
		return role;
	}

	public void setRole(int role) {
		this.role = role;
	}

	public String getPermission() {
		return permission;
	}

	public void setPermission(String permission) {
		this.permission = permission;
	}

	// plugin
	public boolean validPermission(int jobGroup){
		if (this.role == 1) {
			return true;
		} else {
			if (StringUtils.hasText(this.permission)) {
				for (String permissionItem : this.permission.split(",")) {
					if (String.valueOf(jobGroup).equals(permissionItem)) {
						return true;
					}
				}
			}
			return false;
		}

	}

}
