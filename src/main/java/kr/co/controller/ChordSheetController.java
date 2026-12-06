package kr.co.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;

@Controller
@RequestMapping("/chords")
public class ChordSheetController {

	@RequestMapping(method = RequestMethod.GET)
	public String list() {
		return "chords/list";
	}
}
