package kr.co.controller;

import javax.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;

/**
 * Routes visitors to the landing page and signed-in members to the dashboard.
 */
@Controller
public class HomeController {
	
	@RequestMapping(value = "/", method = RequestMethod.GET)
	public String home(HttpSession session) {
		if (session.getAttribute("member") != null) {
			return "dashboard";
		}
		return "landing";
	}
	
}
