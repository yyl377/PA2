class Main inherits IO {
	

	(* 测试所有关键字 *)
	test_keywords(): Object {
		if true then
			while false loop
				let x: Int <- 0 in
					case x of
						y: Int => new Int;
					esac
			pool
		else
			not isvoid self
		fi
	};

	(* 测试字符串和转义 *)
	test_strings(): String {
		"Hello\nWorld\t\"Quote\"\\Backslash"
	};

	(* 测试注释 *)
	test_comments(): Int {
		(* 单行注释 *)
		(* 多行
		   注释 *)
		(* 嵌套 (* 注释 *) 测试 *)
		42
	};

	main(): Object {
		{
			test_keywords();
			test_strings();
			test_comments();
			out_string("Hello\nCool!\n");
		}
	};
};
