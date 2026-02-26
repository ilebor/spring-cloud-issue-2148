package com.example.demo;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(value = "from")
public class DemoProperties {

	private String cm;

	private String secrets;

	public String getCm() {
		return cm;
	}

	public void setCm(String cm) {
		this.cm = cm;
	}

	public String getSecrets() {
		return secrets;
	}

	public void setSecrets(String secrets) {
		this.secrets = secrets;
	}
}
