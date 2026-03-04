package com.example.demo;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class DemoController {

	private final DemoProperties demoProperties;

	public DemoController(DemoProperties demoProperties) {
		this.demoProperties = demoProperties;
	}

	@GetMapping("/cm")
	String getCm() {
		return demoProperties.getCm();
	}

	@GetMapping("/secrets")
	String getSecrets() {
		return demoProperties.getSecrets();
	}

}
